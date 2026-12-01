# Viewer and report ------------------------------------------------------------

.mermaid_init <- paste0(
  "mermaid.initialize({ startOnLoad: false, maxTextSize: 10000000 });\n",
  "mermaid.run();\n"
)

# Mermaid version tidynodes was tested with (styling relies on its HTML labels).
.mermaid_version <- "11.16.1"

.mermaid_cache_file <- function() {
  file.path(tools::R_user_dir("tidynodes", "cache"), "mermaid.min.js")
}

# Where Mermaid comes from: argument, option, downloaded copy, or the CDN.
.mermaid_source <- function(mermaid_js = NULL) {
  src <- mermaid_js %||% getOption("tidynodes.mermaid_js")
  if (is.null(src)) {
    cached <- .mermaid_cache_file()
    src <- if (file.exists(cached)) cached else "cdn"
  }
  src
}

.mermaid_script <- function(src) {
  if (identical(src, "cdn")) {
    return(paste0(
      "<script type='module'>\n",
      "import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@", .mermaid_version,
      "/dist/mermaid.esm.min.mjs';\n",
      .mermaid_init, "</script>\n"))
  }
  if (grepl("^https?://", src)) {
    return(paste0("<script src='", src, "'></script>\n<script>\n", .mermaid_init,
                  "</script>\n"))
  }
  if (!file.exists(src)) stop("Mermaid file not found: ", src, call. = FALSE)
  js <- readChar(src, file.size(src), useBytes = TRUE)
  Encoding(js) <- "UTF-8"
  if (grepl("</script", js, fixed = TRUE, useBytes = TRUE)) {
    stop("The Mermaid file contains '</script' and cannot be embedded.", call. = FALSE)
  }
  paste0("<script>", js, "</script>\n<script>\n", .mermaid_init, "</script>\n")
}

#' Download Mermaid for offline use
#'
#' Diagrams are drawn by the 'Mermaid' JavaScript library. By default,
#' [tn_view()] and [tn_report()] load it from the jsDelivr CDN, so viewing a
#' diagram needs an internet connection. `tn_download_mermaid()` downloads the
#' library once into the user cache directory. From then on, [tn_view()] and
#' [tn_report()] embed this copy: diagrams also work offline and reports are
#' self-contained files of about 3.5 MB.
#'
#' To go back to the CDN, delete the file (its path is returned) or set
#' `options(tidynodes.mermaid_js = "cdn")`.
#'
#' @param version Mermaid version to download. `NULL` (default) uses the
#'   version tidynodes was tested with.
#' @param dir Directory to store the file in.
#'
#' @return The path of the downloaded file, invisibly.
#' @seealso [tn_view()], [tn_report()]
#' @examples
#' if (interactive()) {
#'   tn_download_mermaid()
#' }
#' @export
tn_download_mermaid <- function(version = NULL,
                                dir = tools::R_user_dir("tidynodes", "cache")) {
  version <- version %||% .mermaid_version
  url <- sprintf("https://cdn.jsdelivr.net/npm/mermaid@%s/dist/mermaid.min.js", version)
  tmp <- tempfile(fileext = ".js")
  on.exit(unlink(tmp))
  utils::download.file(url, tmp, mode = "wb", quiet = TRUE)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(dir, "mermaid.min.js")
  file.copy(tmp, dest, overwrite = TRUE)
  message("Mermaid ", version, " saved to ", dest)
  invisible(dest)
}

.html_page <- function(mmd, body = "", mermaid_js = NULL, title = "tidynodes",
                       header = "") {
  esc <- function(x) {
    gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE),
                           fixed = TRUE), fixed = TRUE)
  }
  paste0(
    "<!DOCTYPE html>\n<html><head><meta charset='utf-8'><title>", esc(title), "</title>\n",
    "<style>body{font-family:Arial,sans-serif;margin:24px;color:#222}",
    "section{border-top:1px solid #ddd;padding:14px 0}.meta{color:#777;font-size:12px}",
    "pre{background:#f6f6f6;padding:8px;overflow:auto}img{max-width:100%}</style>\n",
    "</head><body>\n", header, "\n",
    "<pre class='mermaid'>", esc(unclass(mmd)), "</pre>\n", body, "\n",
    .mermaid_script(.mermaid_source(mermaid_js)),
    "</body></html>\n")
}

.write_html <- function(html, file) {
  writeBin(charToRaw(enc2utf8(html)), file)
  invisible(file)
}

.output_html <- function(o) {
  pre <- function(x) paste0("<pre>", .esc(paste(x, collapse = "\n")), "</pre>")
  if (isTRUE(o$planned)) {
    if (o$kind == "file") {
      return(sprintf("<p><i>Not executed \u2014 will write</i> <code>%s</code></p>",
                     .esc(o$path)))
    }
    return(paste0("<p><i>Not executed \u2014 build the graph with ",
                  "<code>execute = TRUE</code> to see this output.</i></p>"))
  }
  switch(o$kind,
    plot = if (!is.null(o$full)) {
      sprintf("<img src='data:%s;base64,%s'/>", o$mime %||% "image/png", o$full)
    } else {
      "<p>[plot]</p>"
    },
    table = o$html %||% (if (length(o$text)) pre(o$text) else "<p>[table]</p>"),
    file = paste0(
      sprintf("<p>File: <a href='%s'>%s</a> (%s)</p>", .esc(o$path), .esc(o$path),
              .fmt_size(o$size)),
      if (!is.null(o$full)) sprintf("<img src='data:%s;base64,%s'/>", o$mime, o$full)
      else if (length(o$text)) pre(o$text) else ""),
    console = pre(o$text),
    "")
}

#' Show a graph in the viewer
#'
#' Opens the diagram in the RStudio/Positron viewer pane, or in the browser
#' when no viewer is available.
#'
#' @param graph A `tn_graph` object from [tn_graph()] or [tn_pipe()].
#' @param mermaid_js Where the Mermaid library comes from. `NULL` (default):
#'   the copy saved by [tn_download_mermaid()] if there is one, otherwise the
#'   jsDelivr CDN (needs internet). Can also be `"cdn"`, the path of a local
#'   `mermaid.min.js` file (embedded into the page) or the URL of one. The
#'   default can be changed with `options(tidynodes.mermaid_js = ...)`.
#' @param ... Passed to [tn_mermaid()], e.g. `direction = "TB"`.
#'
#' @return The path of the temporary HTML file, invisibly.
#' @seealso [tn_report()], [tn_mermaid()]
#' @examples
#' if (interactive()) {
#'   tn_view(tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE))
#' }
#' @export
tn_view <- function(graph, mermaid_js = NULL, ...) {
  stopifnot(inherits(graph, "tn_graph"))
  f <- tempfile(fileext = ".html")
  .write_html(.html_page(tn_mermaid(graph, ...), mermaid_js = mermaid_js), f)
  viewer <- getOption("viewer", utils::browseURL)
  viewer(f)
  invisible(f)
}

#' Write an HTML report
#'
#' Writes a single HTML file with the diagram on top and every output below:
#' full-size plots, tables, console output and links to files written. Each
#' output section is headed by its `#@` comment; clicking a preview card in the
#' diagram jumps to it. Failed steps are listed first.
#'
#' @param graph A `tn_graph` object from [tn_graph()] or [tn_pipe()].
#' @param file Path of the HTML file to write.
#' @param open Open the report in the browser afterwards.
#' @param mermaid_js Where the Mermaid library comes from; see [tn_view()]. With
#'   a local copy (see [tn_download_mermaid()]) the report is self-contained
#'   (about 3.5 MB) and works offline; with `"cdn"` it is small but needs
#'   internet to display.
#' @param title Title of the HTML page.
#' @param ... Passed to [tn_mermaid()].
#'
#' @return `file`, invisibly.
#' @seealso [tn_view()], [tn_graph()]
#' @examples
#' g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE)
#' out <- tn_report(g, tempfile(fileext = ".html"), open = FALSE, mermaid_js = "cdn")
#' file.exists(out)
#' @export
tn_report <- function(graph, file, open = interactive(), mermaid_js = NULL,
                      title = "tidynodes report", ...) {
  stopifnot(inherits(graph, "tn_graph"))
  n <- graph$nodes
  errs <- n[n$status == "r", , drop = FALSE]
  body <- character(0)
  if (nrow(errs)) {
    body <- c(body, paste0(
      "<section><h3>Errors</h3><ul>",
      paste0("<li><b>", errs$id, " ", .esc(errs$name), "</b>: <code>", .esc(errs$code),
             "</code> \u2014 ", .esc(errs$message), "</li>", collapse = ""),
      "</ul></section>"))
  }
  for (id in names(graph$outputs)) {
    nd <- n[n$id == id, ]
    heading <- if (nzchar(nd$comment)) nd$comment else nd$name
    body <- c(body, sprintf(
      paste0("<section id='out-%s'><h3>%s</h3>",
             "<p class='meta'>%s \u00b7 %s \u00b7 <code>%s</code></p>%s</section>"),
      id, .esc(heading), id, .esc(nd$name), .esc(nd$code),
      paste(vapply(graph$outputs[[id]], .output_html, character(1)), collapse = "\n")))
  }
  html <- .html_page(tn_mermaid(graph, ...), paste(body, collapse = "\n"),
                     mermaid_js = mermaid_js, title = title,
                     header = paste0("<h1>", .esc(title), "</h1>"))
  .write_html(html, file)
  if (open) utils::browseURL(file)
  invisible(file)
}
