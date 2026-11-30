# Output detection ------------------------------------------------------------

.table_classes <- c("tinytable", "gt_tbl", "knitr_kable", "kableExtra", "flextable",
                    "huxtable", "datatables")

.is_ggplot <- function(x) inherits(x, c("ggplot", "ggplot2::ggplot"))

#' Output handlers
#'
#' When a graph is built with `execute = TRUE`, the value of every step is
#' offered to a list of handlers. The first handler whose `detect()` returns
#' `TRUE` turns the value into an output preview. The defaults recognise
#' 'ggplot2' plots and tables from 'tinytable' (the default output of
#' 'modelsummary'), 'gt', 'knitr'/'kableExtra', 'flextable' and 'huxtable'.
#'
#' Files written to disk, base R graphics and console output are detected
#' separately and need no handler.
#'
#' To add your own handlers, set the option `tidynodes.handlers` to a list that
#' extends `tn_handlers()`. Each handler is a list with
#' * `kind`: `"plot"` or `"table"`, which decides how the preview is drawn;
#' * `detect`: a function of the value returning `TRUE` or `FALSE`;
#' * `render`: a function `(value, thumbnails)` returning a list with any of
#'   `thumb` and `full` (base64-encoded PNG), `mime`, `text` (character lines),
#'   `html` (used by [tn_report()]) and `label`.
#'
#' @return A named list of handlers.
#' @seealso [tn_graph()]
#' @examples
#' names(tn_handlers())
#'
#' # recognise 'gtsummary' tables (shown by name only)
#' my_handlers <- c(tn_handlers(), list(gtsummary = list(
#'   kind = "table",
#'   detect = function(v) inherits(v, "gtsummary"),
#'   render = function(v, thumbnails) list(label = "gtsummary table")
#' )))
#' old <- options(tidynodes.handlers = my_handlers)
#' options(old)
#' @export
tn_handlers <- function() {
  list(
    ggplot = list(kind = "plot", detect = .is_ggplot, render = function(v, thumbnails) {
      list(thumb = if (thumbnails) .ggsave_b64(v, 3, 2, 100),
           full = .ggsave_b64(v, 7, 4.5, 96), mime = "image/png")
    }),
    table = list(kind = "table", detect = function(v) inherits(v, .table_classes),
                 render = function(v, thumbnails) {
      list(text = .table_text(v), html = .table_html(v), label = class(v)[1])
    })
  )
}

.b64 <- function(path) {
  if (is.null(path) || !file.exists(path)) return(NULL)
  raw <- readBin(path, "raw", file.size(path))
  as.character(jsonlite::base64_enc(raw))
}

.ggsave_b64 <- function(p, w, h, dpi) {
  f <- tempfile(fileext = ".png")
  on.exit(unlink(f))
  ok <- tryCatch({
    ggplot2::ggsave(f, p, width = w, height = h, dpi = dpi)
    TRUE
  }, error = function(e) FALSE)
  if (ok) .b64(f) else NULL
}

.table_text <- function(v) {
  out <- tryCatch({
    if (inherits(v, "tinytable")) {
      tinytable::save_tt(v, output = "markdown")
    } else if (inherits(v, "knitr_kable") && !grepl("<table", v[1], fixed = TRUE)) {
      as.character(v)
    } else {
      character(0)
    }
  }, error = function(e) character(0))
  unlist(strsplit(out, "\n", fixed = TRUE))
}

.table_html <- function(v) {
  tryCatch({
    if (inherits(v, "tinytable")) {
      tinytable::save_tt(v, output = "html")
    } else if (inherits(v, "gt_tbl")) {
      as.character(gt::as_raw_html(v))
    } else if (inherits(v, "flextable")) {
      as.character(flextable::htmltools_value(v))
    } else if (inherits(v, "huxtable")) {
      huxtable::to_html(v)
    } else if (inherits(v, c("knitr_kable", "kableExtra")) &&
               grepl("<table", v[1], fixed = TRUE)) {
      as.character(v)
    } else {
      NULL
    }
  }, error = function(e) NULL)
}

.render_file <- function(f, thumbnails) {
  ext <- tolower(tools::file_ext(f))
  out <- list(kind = "file", path = f, size = file.size(f), ext = ext)
  if (ext %in% c("png", "jpg", "jpeg") && out$size < 400e3) {
    out$mime <- if (ext == "png") "image/png" else "image/jpeg"
    out$full <- .b64(f)
    if (thumbnails) out$thumb <- out$full
  } else if (ext %in% c("csv", "tsv", "txt", "md", "tex", "json", "r", "qmd")) {
    out$text <- readLines(f, n = 4, warn = FALSE)
  }
  out
}

# Arguments that usually hold an output path; plus unnamed string literals ("x.csv").
.file_args <- c("file", "path", "filename", "output", "con", "file_name", "target",
                "destfile", "outfile", "filepath")

.has_ext <- function(x) grepl("\\.[A-Za-z0-9]{1,6}$", x)

# Functions that typically build a path; their results are safe to evaluate early.
.path_fns <- c("file.path", "paste0", "paste", "here", "sprintf", "glue", "path")

# Executed mode: evaluate path-like arguments so computed paths are found too.
.file_candidates <- function(run, ev) {
  args <- as.list(run)[-1L]
  if (!length(args)) return(character(0))
  nms <- names(args) %||% rep("", length(args))
  out <- character(0)
  for (i in seq_along(args)) {
    if (.is_missing_arg(args[[i]])) next
    a <- args[[i]]
    pathlike <- is.character(a) || is.symbol(a) ||
      (is.call(a) && .fun_name(a) %in% .path_fns)
    if (nms[i] %in% .file_args || (!nzchar(nms[i]) && pathlike)) {
      v <- tryCatch(eval(args[[i]], ev), error = function(e) NULL)
      if (is.character(v) && length(v) == 1L && .has_ext(v)) out <- c(out, v)
    }
  }
  unique(out)
}

# Static mode: only literal paths, nothing is evaluated.
.literal_paths <- function(call, category) {
  if (category == "source" || !is.call(call)) return(character(0))
  args <- as.list(call)[-1L]
  if (!length(args)) return(character(0))
  nms <- names(args) %||% rep("", length(args))
  out <- character(0)
  for (i in seq_along(args)) {
    if (.is_missing_arg(args[[i]])) next
    a <- args[[i]]
    if ((nms[i] %in% .file_args || (category == "sink" && !nzchar(nms[i]))) &&
        is.character(a) && length(a) == 1L && .has_ext(a)) {
      out <- c(out, a)
    }
  }
  unique(out)
}

# Static mode: which outputs would this call produce? Inferred from the code only.
.static_outputs <- function(category, icon, call) {
  files <- .literal_paths(call, category)
  outs <- list()
  if (category == "viz" && icon == "plot") {
    outs <- c(outs, list(list(kind = "plot", planned = TRUE)))
  }
  if (category == "viz" && icon == "grid" && !length(files)) {
    outs <- c(outs, list(list(kind = "table", planned = TRUE)))
  }
  if (icon == "console") outs <- c(outs, list(list(kind = "console", planned = TRUE)))
  for (f in files) outs <- c(outs, list(list(kind = "file", path = f, planned = TRUE)))
  outs
}

.base_plot_fns <- c("plot", "hist", "barplot", "boxplot", "pairs", "image", "matplot",
                    "qqnorm", "mosaicplot", "heatmap", "stripchart", "dotchart", "pie",
                    "curve", "contour", "persp", "coplot")
