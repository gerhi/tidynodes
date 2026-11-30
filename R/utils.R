`%||%` <- function(a, b) if (is.null(a)) b else a

# Escape text for use inside an HTML attribute or element within a Mermaid label.
.esc <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub("\"", "&quot;", x, fixed = TRUE)
  gsub("'", "&apos;", x, fixed = TRUE)
}

.trunc <- function(x, n) ifelse(nchar(x) > n, paste0(substr(x, 1, n - 1), "\u2026"), x)

.deparse <- function(x) paste(deparse(x, width.cutoff = 500L), collapse = " ")

.fmt_size <- function(s) {
  if (is.null(s) || is.na(s)) return("?")
  if (s < 1024) return(paste(s, "B"))
  if (s < 1024^2) return(sprintf("%.1f kB", s / 1024))
  sprintf("%.1f MB", s / 1024^2)
}

.is_missing_arg <- function(x) identical(x, quote(expr = ))
