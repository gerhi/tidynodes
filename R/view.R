# Viewer and report ------------------------------------------------------------

.mermaid_init <- paste0(
  "mermaid.initialize({ startOnLoad: false, maxTextSize: 10000000 });\n",
  "mermaid.run();\n"
)

# Mermaid either inlined from the bundled copy (works offline, ~3.5 MB) or loaded
# from a CDN (small file, needs internet).
.mermaid_script <- function(mermaid_js) {
  if (mermaid_js == "cdn") {
    return(paste0(
      "<script type='module'>\n",
      "import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs';\n",
      .mermaid_init, "</script>\n"))
  }
  path <- system.file("js", "mermaid.min.js", package = "tidynodes")
  if (!nzchar(path)) stop("Bundled mermaid.min.js not found; use mermaid_js = \"cdn\".")
  js <- readChar(path, file.size(path), useBytes = TRUE)
  Encoding(js) <- "UTF-8"
  paste0("<script>", js, "</script>\n<script>\n", .mermaid_init, "</script>\n")
}

.html_page <- function(mmd, body = "", mermaid_js = "bundled", title = "tidynodes",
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
    .mermaid_script(mermaid_js),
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
#' @param mermaid_js Where the Mermaid library comes from: `"bundled"` (the copy
#'   shipped with the package; works offline) or `"cdn"` (loaded from
#'   jsdelivr; needs internet).
#' @param ... Passed to [tn_mermaid()], e.g. `direction = "TB"`.
#'
#' @return The path of the temporary HTML file, invisibly.
#' @seealso [tn_report()], [tn_mermaid()]
#' @examples
#' if (interactive()) {
#'   tn_view(tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE))
#' }
#' @export
tn_view <- function(graph, mermaid_js = c("bundled", "cdn"), ...) {
  stopifnot(inherits(graph, "tn_graph"))
  mermaid_js <- match.arg(mermaid_js)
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
#' @param mermaid_js `"bundled"` makes the file self-contained (about 3.5 MB,
#'   works offline); `"cdn"` keeps it small but needs internet to display.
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
tn_report <- function(graph, file, open = interactive(), mermaid_js = c("bundled", "cdn"),
                      title = "tidynodes report", ...) {
  stopifnot(inherits(graph, "tn_graph"))
  mermaid_js <- match.arg(mermaid_js)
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
