# Expression helpers --------------------------------------------------------

.fun_name <- function(e) {
  h <- e[[1]]
  if (is.symbol(h)) return(as.character(h))
  if (is.call(h) && as.character(h[[1]]) %in% c("::", ":::")) return(as.character(h[[3]]))
  "<fn>"
}

.args_text <- function(args) {
  if (!length(args)) return("")
  nms <- names(args) %||% rep("", length(args))
  parts <- vapply(seq_along(args), function(i) {
    v <- .deparse(args[[i]])
    if (nzchar(nms[i])) paste(nms[i], "=", v) else v
  }, character(1))
  paste(parts, collapse = ", ")
}

# The native pipe |> is nested at parse time; rewrite magrittr's %>% the same way.
.unpipe <- function(e) {
  if (!is.call(e)) return(e)
  if (identical(e[[1]], as.symbol("%>%"))) {
    lhs <- e[[2]]
    rhs <- e[[3]]
    if (is.symbol(rhs)) rhs <- as.call(list(rhs))
    args <- as.list(rhs)[-1L]
    dot <- vapply(args, identical, logical(1), as.symbol("."))
    new <- if (any(dot)) {
      args[dot] <- list(lhs)
      as.call(c(list(rhs[[1]]), args))
    } else {
      as.call(c(list(rhs[[1]], lhs), args))
    }
    return(.unpipe(new))
  }
  for (i in seq_along(e)[-1L]) {
    if (is.call(e[[i]])) e[[i]] <- .unpipe(e[[i]])
  }
  e
}

# Positions (within the argument list) of data arguments: named ones first.
.data_args <- function(e, n, arg_names) {
  args <- as.list(e)[-1L]
  if (n == 0 || !length(args)) return(integer(0))
  nms <- names(args) %||% rep("", length(args))
  cand <- c(which(nms %in% arg_names), which(nms == ""))
  ok <- vapply(cand, function(i) {
    is.call(args[[i]]) || (is.symbol(args[[i]]) && nzchar(as.character(args[[i]])))
  }, logical(1))
  cand <- cand[ok]
  if (is.finite(n)) cand <- utils::head(cand, n)
  cand
}

# Index paths into the call for every data input; list(m1, m2) is expanded if allowed.
.input_paths <- function(e, info) {
  paths <- list()
  for (i in .data_args(e, info$inputs, info$args)) {
    a <- e[[i + 1L]]
    if (isTRUE(info$expand_list) && is.call(a) && .fun_name(a) %in% c("list", "c")) {
      for (j in seq_along(a)[-1L]) paths[[length(paths) + 1L]] <- c(i + 1L, j)
    } else {
      paths[[length(paths) + 1L]] <- i + 1L
    }
  }
  paths
}

.get_at <- function(e, p) {
  for (k in p) e <- e[[k]]
  e
}

.set_at <- function(e, p, v) {
  if (length(p) == 1L) {
    e[[p]] <- v
    return(e)
  }
  e[[p[1]]] <- .set_at(e[[p[1]]], p[-1], v)
  e
}

.dims <- function(x) {
  if (!is.data.frame(x)) return("")
  out <- sprintf("%s \u00d7 %s", format(nrow(x), big.mark = ","), ncol(x))
  if (inherits(x, "grouped_df")) out <- paste(out, "\u00b7 grouped")
  out
}
