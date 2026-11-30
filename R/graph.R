# Graph building and execution -------------------------------------------------

.new_graph <- function(env, execute, thumbnails = TRUE) {
  g <- new.env(parent = emptyenv())
  g$nodes <- list(); g$edges <- list(); g$syms <- list(); g$outputs <- list()
  g$fn_count <- list(); g$comments <- list(); g$used <- list(); g$values <- list()
  g$env <- env; g$execute <- execute; g$thumbnails <- thumbnails
  g
}

# Run one step: capture console text, warnings, plots and files written.
.execute <- function(g, fn, run, parents) {
  ev <- new.env(parent = g$env)
  for (k in seq_along(parents)) assign(paste0(".in", k), parents[[k]]$value, envir = ev)
  files <- .file_candidates(run, ev)
  before <- file.mtime(files)
  plot_file <- NULL
  if (fn %in% .base_plot_fns && grDevices::dev.cur() == 1L) {   # only if no device is open
    plot_file <- tempfile(fileext = ".png")
    grDevices::png(plot_file, width = 700, height = 450, res = 96)
    grDevices::dev.control("enable")
  }
  warns <- character(0)
  res <- NULL
  console <- utils::capture.output(res <- tryCatch(
    withCallingHandlers(
      list(ok = TRUE, r = withVisible(eval(run, ev))),
      warning = function(w) {
        warns <<- c(warns, conditionMessage(w))
        invokeRestart("muffleWarning")
      },
      message = function(m) invokeRestart("muffleMessage")),
    error = function(err) list(ok = FALSE, m = conditionMessage(err))))
  drew <- FALSE
  if (!is.null(plot_file)) {
    drew <- length(grDevices::recordPlot()[[1]]) > 0
    grDevices::dev.off()
  }
  if (!res$ok) {
    return(list(status = "r", value = NULL, visible = FALSE, msg = res$m,
                warnings = warns, outputs = list()))
  }
  v <- res$r$value
  outs <- list()
  for (h in getOption("tidynodes.handlers", tn_handlers())) {
    if (isTRUE(tryCatch(h$detect(v), error = function(e) FALSE))) {
      outs[[length(outs) + 1L]] <- c(list(kind = h$kind), h$render(v, g$thumbnails))
      break
    }
  }
  if (drew) {
    b <- .b64(plot_file)
    outs[[length(outs) + 1L]] <- list(kind = "plot", full = b, mime = "image/png",
                                      thumb = if (g$thumbnails) b)
  }
  written <- files[file.exists(files) & (is.na(before) | file.mtime(files) > before)]
  for (f in written) outs[[length(outs) + 1L]] <- .render_file(f, g$thumbnails)
  if (length(console)) outs[[length(outs) + 1L]] <- list(kind = "console", text = console)
  list(status = "g", value = v, visible = res$r$visible, msg = "", warnings = warns,
       outputs = outs)
}

# Create one node, execute it (or infer its outputs), connect it to its parents.
.step <- function(g, fn, name, category, icon, anno, code, parents, run) {
  key <- NA_character_
  if (!is.na(fn)) {
    k <- (g$fn_count[[fn]] %||% 0L) + 1L
    g$fn_count[[fn]] <- k
    key <- paste0(fn, "#", k)          # k-th call of fn in source order
  }
  id <- paste0("n", length(g$nodes) + 1L)
  st <- list(status = "y", value = NULL, visible = FALSE, msg = "",
             warnings = character(0), outputs = list())
  if (g$execute) {
    if (all(vapply(parents, function(p) p$status == "g", logical(1)))) {
      st <- .execute(g, fn, run, parents)
    }
  } else {
    st$outputs <- .static_outputs(category, icon, run)   # nothing is evaluated
  }
  comment <- ""
  if (!is.na(key) && !is.null(g$comments[[key]])) {
    comment <- g$comments[[key]]
    g$used[[key]] <- TRUE
  }
  g$nodes[[id]] <- list(id = id, fn = if (is.na(fn)) "" else fn, name = name,
                        category = category, icon = icon, annotation = anno, code = code,
                        status = st$status, message = st$msg,
                        warning = paste(st$warnings, collapse = "; "),
                        dims = .dims(st$value), comment = comment)
  if (length(st$outputs)) {
    g$outputs[[id]] <- st$outputs
    is_plot <- vapply(st$outputs, function(o) o$kind == "plot", logical(1))
    if (g$execute && any(is_plot)) g$values[[id]] <- st$value
  }
  for (p in parents) {
    g$edges[[length(g$edges) + 1L]] <- list(from = p$id, to = id, label = .dims(p$value))
  }
  list(id = id, value = st$value, status = st$status, visible = st$visible)
}

.build <- function(e, g) {
  if (is.symbol(e)) {                                   # data object -> source node
    nm <- as.character(e)
    if (!is.null(g$syms[[nm]])) return(g$syms[[nm]])    # one source, many branches
    res <- .step(g, NA_character_, nm, "source", "table", "R object", nm, list(), e)
    g$syms[[nm]] <- res
    return(res)
  }
  if (!is.call(e)) {
    txt <- .deparse(e)
    return(.step(g, NA_character_, "Constant", "other", "gear", txt, txt, list(), e))
  }
  fn <- .fun_name(e)
  if (fn %in% c("<-", "=", "<<-")) return(.build(e[[3]], g))
  if (fn == "(") return(.build(e[[2]], g))

  if (fn == "+") {                                      # ggplot(...) + geom_*() -> one node
    layers <- list()
    base <- e
    while (is.call(base) && .fun_name(base) == "+") {
      layers <- c(list(base[[3]]), layers)
      base <- base[[2]]
    }
    if (is.call(base) && .fun_name(base) == "ggplot") {
      idx <- .data_args(base, 1, "data")
      parents <- lapply(idx, function(i) .build(base[[i + 1L]], g))
      for (k in seq_along(idx)) {
        if (!is.symbol(base[[idx[k] + 1L]])) base[[idx[k] + 1L]] <- as.symbol(paste0(".in", k))
      }
      run <- Reduce(function(acc, l) call("+", acc, l), layers, base)
      anno <- paste(vapply(layers, function(l) if (is.call(l)) .fun_name(l) else .deparse(l),
                           character(1)), collapse = " + ")
      return(.step(g, "ggplot", "Plot", "viz", "plot", anno, .deparse(e), parents, run))
    }
  }

  info <- .tn$verbs[[fn]] %||% .verb(fn, "other", "gear")
  paths <- .input_paths(e, info)
  parents <- lapply(paths, function(p) .build(.get_at(e, p), g))
  run <- e
  for (k in seq_along(paths)) {               # keep symbols (cleaner model calls),
    if (!is.symbol(.get_at(e, paths[[k]]))) {  # substitute intermediate results
      run <- .set_at(run, paths[[k]], as.symbol(paste0(".in", k)))
    }
  }
  idx <- unique(vapply(paths, function(p) p[1], integer(1))) - 1L
  rest <- as.list(e)[-1L]
  if (length(idx)) rest <- rest[-idx]
  anno <- .args_text(rest)
  .step(g, fn, info$node, info$category, info$icon, anno,
        paste0(fn, "(", anno, ")"), parents, run)
}

.as_df <- function(lst, cols) {
  if (!length(lst)) {
    return(as.data.frame(stats::setNames(rep(list(character(0)), length(cols)), cols),
                         stringsAsFactors = FALSE))
  }
  out <- do.call(rbind, lapply(lst, function(r) {
    as.data.frame(r[cols], stringsAsFactors = FALSE)
  }))
  rownames(out) <- NULL
  out
}

.finalize <- function(g) {
  structure(list(
    nodes = .as_df(g$nodes, c("id", "fn", "name", "category", "icon", "annotation", "code",
                              "status", "message", "warning", "dims", "comment")),
    edges = .as_df(g$edges, c("from", "to", "label")),
    outputs = g$outputs,
    values = g$values,
    executed = g$execute
  ), class = "tn_graph")
}

#' Build a node graph from a single pipeline
#'
#' Turns one pipeline, written with `|>` or `%>%`, into a graph of steps. Use
#' [tn_graph()] for whole scripts, including `#@` comments.
#'
#' @param expr A pipeline, e.g. `mtcars |> subset(mpg > 25)`. It is captured
#'   unevaluated.
#' @param execute If `FALSE` (default), the pipeline is only parsed. If `TRUE`,
#'   every step is run, which adds status lights, data dimensions and output
#'   previews.
#' @param thumbnails Store image thumbnails of plot outputs (only used with
#'   `execute = TRUE`).
#' @param env Environment in which the pipeline is evaluated.
#'
#' @return A `tn_graph` object: a list with the data frames `nodes` and
#'   `edges`, the list `outputs` and the flag `executed`.
#' @seealso [tn_graph()], [tn_view()], [tn_mermaid()]
#' @examples
#' g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3))
#' g
#'
#' g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE)
#' g$nodes[c("name", "status", "dims")]
#' @export
tn_pipe <- function(expr, execute = FALSE, thumbnails = TRUE, env = parent.frame()) {
  g <- .new_graph(env, execute, thumbnails)
  .build(.unpipe(substitute(expr)), g)
  .finalize(g)
}

#' Print a tidynodes graph
#'
#' Shows the mode, the number of nodes, edges and outputs, and a table of the
#' nodes.
#'
#' @param x A `tn_graph` object.
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @examples
#' tn_pipe(mtcars |> subset(mpg > 25))
#' @export
print.tn_graph <- function(x, ...) {
  cat("<tn_graph>", if (isTRUE(x$executed)) "executed," else "static (not executed),",
      nrow(x$nodes), "nodes,", nrow(x$edges), "edges,", length(x$outputs), "outputs\n")
  if (nrow(x$nodes)) {
    print(x$nodes[c("id", "name", "annotation", "status", "dims", "comment")],
          row.names = FALSE)
  }
  invisible(x)
}
