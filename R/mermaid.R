# Mermaid renderer -----------------------------------------------------------

# Travels inside the Mermaid frontmatter, so the diagram text is self-contained.
# No double quotes allowed in here.
.tn_css <- paste0(
  ".kn{display:flex;flex-direction:column;align-items:center;gap:3px;max-width:120px;font-family:Arial,sans-serif;white-space:normal}",
  ".kn-name{display:block;font-size:11px;font-weight:bold;color:#222;line-height:1.1;text-align:center;white-space:normal}",
  ".kn-icon{width:38px;height:38px;border-radius:5px;border:1px solid rgba(0,0,0,.35);display:flex;align-items:center;justify-content:center;box-shadow:1px 1px 2px rgba(0,0,0,.25)}",
  ".kn-icon svg,.kn-icon svg *{fill:#2b2b2b !important;stroke:none !important}",
  ".kn-tl{display:flex;gap:2px;align-items:center;background:#ddd;border:1px solid #999;border-radius:5px;padding:1px 3px}",
  ".kn-tl span{width:7px;height:7px;border-radius:50%;background:#bbb;display:inline-block}",
  ".kn-tl .r.on{background:#e33}.kn-tl .y.on{background:#fc0}.kn-tl .g.on{background:#3c3}",
  ".kn-tl .w{background:none;width:auto;height:auto;font-size:9px;line-height:9px;color:#b8860b}",
  ".kn-anno{display:block;font-size:9px;color:#555;font-family:monospace;text-align:center;line-height:1.15;white-space:normal;overflow-wrap:anywhere}",
  ".kn-note{display:block;font-size:9.5px;font-style:italic;color:#5a4a00;background:#fff6c2;border:1px solid #e3d27a;border-radius:3px;padding:2px 4px;line-height:1.2;white-space:normal;text-align:center}",
  ".kn-card{display:flex;flex-direction:column;gap:3px;align-items:flex-start;background:#fff;border:1px solid #c8c8c8;border-radius:4px;padding:5px;box-shadow:1px 1px 3px rgba(0,0,0,.15);max-width:215px;white-space:normal;font-family:Arial,sans-serif}",
  ".kn-cap{display:block;font-size:10.5px;font-weight:bold;color:#333;line-height:1.2;white-space:normal;text-align:left}",
  ".kn-card img{object-fit:contain;background:#fff;border:1px solid #eee}",
  ".kn-pre{display:block;font-family:monospace;font-size:8.5px;color:#333;background:#f6f6f6;border-radius:3px;padding:3px 4px;white-space:pre;text-align:left;line-height:1.3}",
  ".kn-file{display:block;font-family:monospace;font-size:9.5px;color:#333;text-align:left}",
  ".kn-file svg path{fill:#777 !important;stroke:none !important}",
  ".kn-card.pl{border-style:dashed;box-shadow:none;background:#fcfcfc}",
  ".kn-ph{display:block;font-size:9.5px;color:#888;font-style:italic;text-align:left}",
  "a.kn-link,a.kn-link:hover{text-decoration:none;color:inherit;display:inline-block}",
  ".edgeLabel,.edgeLabel p,.edgeLabel span{font-size:10px !important;color:#666 !important;background:#fff !important;font-family:monospace}",
  ".edgeLabel rect{fill:#fff !important;opacity:1}"
)

.kind_label <- c(plot = "Plot", table = "Table", file = "File written",
                 console = "Console output")

.doc_icon <- "<svg width='9' height='11' viewBox='0 0 24 24'><path d='M5 2h10l5 5v15H5z' fill='#666'/></svg> "

.pre <- function(lines, n = 5, w = 38) {
  lines <- sub("\\s+$", "", gsub("\t", "    ", lines))
  while (length(lines) && !nzchar(lines[1])) lines <- lines[-1]
  more <- length(lines) > n
  lines <- .trunc(utils::head(lines, n), w)
  if (more) lines <- c(lines, "\u22ee")
  paste0("<span class='kn-pre'>", paste(.esc(lines), collapse = "<br/>"), "</span>")
}

.node_line <- function(nd, max_chars, has_out) {
  on <- function(s) if (nd$status == s) " on" else ""
  lights <- sprintf("<span class='r%s'></span><span class='y%s'></span><span class='g%s'></span>",
                    on("r"), on("y"), on("g"))
  if (nzchar(nd$warning)) lights <- paste0(lights, "<span class='w'>\u26a0</span>")
  tip <- nd$code
  if (nzchar(nd$message)) tip <- paste0(tip, "  \u2716 ", nd$message)
  if (nzchar(nd$warning)) tip <- paste0(tip, "  \u26a0 ", nd$warning)
  note <- if (nzchar(nd$comment) && !has_out) {
    paste0("<span class='kn-note'>", .esc(nd$comment), "</span>")
  } else {
    ""
  }
  sprintf(paste0(
    "  %s[\"<span class='kn' title='%s'><span class='kn-name'>%s</span>",
    "<span class='kn-icon' style='background:%s'>",
    "<svg width='22' height='22' viewBox='0 0 24 24'>%s</svg></span>",
    "<span class='kn-tl'>%s</span><span class='kn-anno'>%s</span>%s</span>\"]:::bare"),
    nd$id, .esc(tip), .esc(nd$name), .colors[[nd$category]], .icons[[nd$icon]],
    lights, .esc(.trunc(nd$annotation, max_chars)), note)
}

.img <- function(mime, b64) {
  sprintf("<img src='data:%s;base64,%s' width='150' height='100'/>", mime %||% "image/png",
          b64)
}

.card_body <- function(o, thumbnails) {
  if (isTRUE(o$planned)) {                              # static mode: placeholder only
    if (o$kind == "file") {
      return(paste0("<span class='kn-file'>", .doc_icon, .esc(basename(o$path)), "</span>",
                    "<span class='kn-ph'>will be written</span>"))
    }
    return(sprintf("<span class='kn-ph'>%s \u00b7 not executed</span>",
                   tolower(unname(.kind_label[o$kind]))))
  }
  switch(o$kind,
    plot = if (thumbnails && !is.null(o$thumb)) .img(o$mime, o$thumb) else
      "<span class='kn-file'>[plot]</span>",
    table = if (length(o$text)) .pre(o$text) else
      sprintf("<span class='kn-file'>[%s]</span>", .esc(o$label %||% "table")),
    file = paste0("<span class='kn-file'>", .doc_icon, .esc(basename(o$path)), "</span>",
                  if (thumbnails && !is.null(o$thumb)) .img(o$mime, o$thumb)
                  else if (length(o$text)) .pre(o$text) else ""),
    console = .pre(o$text),
    "")
}

.card_line <- function(id, nd, outs, thumbnails) {
  lab <- unname(.kind_label[outs[[1]]$kind])
  cap <- if (nzchar(nd$comment)) nd$comment else if (is.na(lab)) "Output" else lab
  body <- vapply(utils::head(outs, 2), .card_body, character(1), thumbnails = thumbnails)
  planned <- all(vapply(outs, function(o) isTRUE(o$planned), logical(1)))
  sprintf(paste0("  %s_out[\"<a class='kn-link' href='#out-%s'><span class='kn-card%s'>",
                 "<span class='kn-cap'>%s</span>%s</span></a>\"]:::bare"),
          id, id, if (planned) " pl" else "", .esc(cap), paste(body, collapse = ""))
}

#' Mermaid code for a graph
#'
#' Renders a graph as Mermaid flowchart code with KNIME-style nodes: a name, a
#' coloured icon, status lights and the step's arguments. Outputs are linked
#' to preview cards with a dotted line. Styling travels inside the code, so it
#' can be pasted into any Mermaid renderer (for example
#' <https://mermaid.live>).
#'
#' Mermaid refuses code longer than 50,000 characters by default. Plot
#' thumbnails make the code much longer, so use `thumbnails = FALSE` for
#' portable code. [tn_view()] and [tn_report()] raise the limit.
#'
#' @param graph A `tn_graph` object from [tn_graph()] or [tn_pipe()].
#' @param direction Layout direction: `"LR"` (left to right) or `"TB"` (top to
#'   bottom).
#' @param max_chars Maximum length of the argument text under a node.
#' @param edge_labels Show data dimensions on the arrows (executed graphs only).
#' @param previews Draw preview cards for outputs.
#' @param thumbnails Embed plot thumbnails in the preview cards.
#'
#' @return A character string of class `tn_mermaid`.
#' @seealso [tn_view()], [tn_report()]
#' @examples
#' g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3))
#' code <- tn_mermaid(g)
#' substr(code, 1, 60)
#' @export
tn_mermaid <- function(graph, direction = c("LR", "TB"), max_chars = 40,
                       edge_labels = TRUE, previews = TRUE, thumbnails = TRUE) {
  stopifnot(inherits(graph, "tn_graph"))
  direction <- match.arg(direction)
  head <- c("---", "config:", "  theme: base",
            "  themeVariables:", "    fontFamily: Arial, sans-serif", "    lineColor: '#555'",
            "  flowchart:", "    curve: linear", "    padding: 2",
            paste0("  themeCSS: \"", .tn_css, "\""), "---",
            paste("flowchart", direction))
  n <- graph$nodes
  ed <- graph$edges
  outs <- if (previews) graph$outputs else list()
  nodes <- vapply(seq_len(nrow(n)), function(i) {
    .node_line(n[i, ], max_chars, has_out = n$id[i] %in% names(outs))
  }, character(1))
  cards <- vapply(names(outs), function(id) {
    .card_line(id, n[n$id == id, ], outs[[id]], thumbnails)
  }, character(1))
  edges <- vapply(seq_len(nrow(ed)), function(i) {
    if (edge_labels && nzchar(ed$label[i])) {
      sprintf("  %s -- \"%s\" --> %s", ed$from[i], ed$label[i], ed$to[i])
    } else {
      sprintf("  %s --> %s", ed$from[i], ed$to[i])
    }
  }, character(1))
  card_edges <- if (length(outs)) sprintf("  %s -.- %s_out", names(outs), names(outs))
  out <- paste(c(head, nodes, cards, edges, card_edges, "  classDef bare fill:none,stroke:none"),
               collapse = "\n")
  structure(out, class = "tn_mermaid")
}

#' Print Mermaid code
#'
#' Prints the code so it can be copied, e.g. into <https://mermaid.live>.
#'
#' @param x A `tn_mermaid` object from [tn_mermaid()].
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @examples
#' tn_mermaid(tn_pipe(mtcars |> subset(mpg > 25)))
#' @export
print.tn_mermaid <- function(x, ...) {
  cat(unclass(x), "\n", sep = "")
  invisible(x)
}
