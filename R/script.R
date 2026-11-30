# Scripts: #@ comments, statement-by-statement processing ----------------------

.setup_fns <- c("library", "require", "requireNamespace", "options", "set.seed", "source",
                "theme_set", "Sys.setenv", "Sys.setlocale",
                "suppressPackageStartupMessages", "conflicts_prefer", "rm", "setwd",
                "invisible")

.stmt_kind <- function(e) {
  if (!is.call(e)) return("expr")
  fn <- .fun_name(e)
  if (fn %in% c(.setup_fns, "if", "for", "while", "repeat", "{")) return("setup")
  if (fn %in% c("<-", "=", "<<-")) {
    if (is.call(e[[3]]) && identical(e[[3]][[1]], as.symbol("function"))) return("setup")
    if (is.symbol(e[[2]])) return("assign")
    return("setup")                                     # e.g. names(x) <- ...: run only
  }
  "expr"
}

# Map #@ comments to steps (key "fn#k") or to whole statements.
.comment_map <- function(exprs, marker, skip) {
  out <- list(by_key = list(), key_stmt = list(), by_stmt = list())
  pd <- utils::getParseData(exprs)
  sr <- attr(exprs, "srcref")
  if (is.null(pd) || is.null(sr) || !length(sr)) return(out)
  pd <- pd[order(pd$line1, pd$col1), ]
  starts <- vapply(sr, function(s) as.integer(s[1]), integer(1))
  ends <- vapply(sr, function(s) as.integer(s[3]), integer(1))
  stmt_of <- function(ln) {
    i <- which(ends >= ln)[1]
    if (is.na(i)) length(ends) else i
  }
  pd$stmt <- vapply(pd$line1, stmt_of, integer(1))
  fns <- pd[pd$token == "SYMBOL_FUNCTION_CALL" & !skip[pd$stmt], ]
  fns$key <- if (nrow(fns)) {
    paste0(fns$text, "#", stats::ave(seq_len(nrow(fns)), fns$text, FUN = seq_along))
  } else character(0)
  code <- pd[pd$terminal & pd$token != "COMMENT", ]
  com <- pd[pd$token == "COMMENT" & startsWith(pd$text, marker), ]
  add <- function(lst, key, txt) {
    lst[[key]] <- paste(c(lst[[key]], txt), collapse = " ")
    lst
  }
  for (i in seq_len(nrow(com))) {
    ln <- com$line1[i]
    cl <- com$col1[i]
    s <- com$stmt[i]
    txt <- trimws(substring(com$text[i], nchar(marker) + 1L))
    if (ln < starts[s]) {                               # own line above the statement
      out$by_stmt <- add(out$by_stmt, as.character(s), txt)
      next
    }
    trailing <- any(code$line1 == ln & code$col1 < cl)
    cand <- if (trailing) {
      fns[fns$line1 == ln & fns$col1 < cl & fns$stmt == s, ]
    } else {
      fns[(fns$line1 > ln | (fns$line1 == ln & fns$col1 > cl)) & fns$stmt == s, ]
    }
    if (nrow(cand)) {
      out$by_key <- add(out$by_key, cand$key[1], txt)
      out$key_stmt[[cand$key[1]]] <- s
    } else {
      out$by_stmt <- add(out$by_stmt, as.character(s), txt)
    }
  }
  out
}

.rule <- function(left, right = "") {
  if (requireNamespace("cli", quietly = TRUE)) {
    cat(format(cli::rule(left = left, right = right)), "\n", sep = "")
  } else {
    w <- getOption("width", 80)
    l <- paste0("-- ", left, " ")
    r <- if (nzchar(right)) paste0(" ", right, " --") else ""
    cat(l, strrep("-", max(3, w - nchar(l) - nchar(r))), r, "\n", sep = "")
  }
}

# Print outputs of the given nodes to the console/terminal, headed by their comment.
.echo <- function(g, ids, show_plots) {
  for (id in ids) {
    nd <- g$nodes[[id]]
    head <- if (nzchar(nd$comment)) nd$comment else nd$name
    if (nd$status == "r") {
      .rule(head, paste(id, "\u00b7", nd$name))
      cat("  \u2716 ", nd$code, ": ", nd$message, "\n", sep = "")
      next
    }
    outs <- g$outputs[[id]]
    if (!length(outs)) next
    .rule(head, paste(id, "\u00b7", nd$name))
    for (o in outs) {
      switch(o$kind,
        plot = {
          cat("  [plot]", if (!is.null(o$full)) "preview stored for tn_view()/tn_report()",
              "\n")
          if (show_plots && !is.null(g$values[[id]])) print(g$values[[id]])
        },
        table = if (length(o$text)) {
          writeLines(paste0("  ", o$text))
        } else {
          cat("  [table]", o$label, "\n")
        },
        file = cat("  [file] ", o$path, " (", .fmt_size(o$size), ")\n", sep = ""),
        console = writeLines(o$text),
        cat("  [", o$kind, "]\n", sep = ""))
    }
    if (nzchar(nd$warning)) cat("  \u26a0 ", nd$warning, "\n", sep = "")
  }
}

#' Build the node graph of an R script
#'
#' Turns a whole script into a graph of steps. Pipelines become chains of nodes,
#' objects assigned in one statement and used in later ones connect the
#' statements, and steps that produce something (plots, tables, files, console
#' output) get a preview card.
#'
#' @section Two modes:
#' * `execute = FALSE` (default): the script is only parsed. Nothing is run, no
#'   files are touched and the data need not exist. Every node is "not
#'   executed" (yellow light). Outputs are inferred from the code: plot and
#'   table functions, writer functions with a literal file name such as
#'   `"results.csv"`, console functions such as `summary()`, and statements
#'   whose result is not assigned. They are drawn as dashed placeholder cards.
#' * `execute = TRUE`: the statements are run in order in `env`. Nodes get a
#'   status light (green = ran, red = error, yellow = not run because an
#'   earlier step failed), arrows show the data dimensions, and outputs are
#'   captured: 'ggplot2' plots and tables via [tn_handlers()], base R graphics,
#'   files written to disk and console output. With `echo = TRUE` every output
#'   is printed to the console or terminal under its `#@` comment.
#'
#' @section Comments:
#' Comments starting with the marker (default `#@`) are rendered:
#' * on their own line above a statement, they caption that statement's output
#'   (or its last step, if it has none);
#' * inside a pipeline or at the end of a line, they belong to that step.
#'
#' Comments are matched to steps by counting calls of the same function in
#' source order. This is reliable for piped code but can attach a comment to
#' the wrong step when calls of the same function are nested directly inside
#' each other.
#'
#' @param file Path to an R script.
#' @param text Alternatively, the code as a character string.
#' @param execute Run the script (`TRUE`) or only parse it (`FALSE`, default).
#' @param marker Prefix of comments that are rendered.
#' @param echo Print outputs with their comments while running. Only used with
#'   `execute = TRUE`.
#' @param thumbnails Store image thumbnails of plots for the diagram.
#' @param show_plots When echoing, also draw plots on the current graphics
#'   device.
#' @param env Environment in which the script is run.
#'
#' @return A `tn_graph` object: a list with the data frames `nodes` and
#'   `edges`, the list `outputs` and the flag `executed`.
#' @seealso [tn_view()], [tn_report()], [tn_mermaid()], [tn_pipe()]
#' @examples
#' script <- system.file("examples", "analysis.R", package = "tidynodes")
#'
#' # parse only: nothing is run
#' g <- tn_graph(script)
#' g
#'
#' # run a small base R script
#' code <- "
#' #@ Cars with more than 25 mpg
#' efficient <- mtcars |> subset(mpg > 25)
#' summary(efficient$mpg)
#' "
#' g <- tn_graph(text = code, execute = TRUE)
#' g$nodes[c("name", "status", "dims", "comment")]
#' @export
tn_graph <- function(file = NULL, text = NULL, execute = FALSE, marker = "#@",
                     echo = execute, thumbnails = TRUE, show_plots = interactive(),
                     env = new.env(parent = globalenv())) {
  if (is.null(file) == is.null(text)) stop("Supply exactly one of `file` or `text`.")
  exprs <- if (!is.null(text)) {
    parse(text = text, keep.source = TRUE)
  } else {
    parse(file, keep.source = TRUE)
  }
  kinds <- vapply(exprs, .stmt_kind, character(1))
  cm <- .comment_map(exprs, marker, skip = kinds == "setup")
  g <- .new_graph(env, execute = execute, thumbnails = thumbnails)
  g$comments <- cm$by_key

  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (kinds[i] == "setup") {
      if (execute) {
        tryCatch(suppressMessages(eval(e, env)),
                 error = function(err) .rule(paste("setup failed:", conditionMessage(err))))
      }
      next
    }
    n_before <- length(g$nodes)
    res <- .build(.unpipe(if (kinds[i] == "assign") e[[3]] else e), g)
    if (kinds[i] == "assign") {
      nm <- as.character(e[[2]])
      g$syms[[nm]] <- res
      if (execute && res$status == "g") assign(nm, res$value, envir = env)
    } else if (is.null(g$outputs[[res$id]])) {
      # a bare statement prints its result at the console
      if (!execute) {
        g$outputs[[res$id]] <- list(list(kind = "console", planned = TRUE))
      } else if (res$status == "g" && isTRUE(res$visible)) {
        g$outputs[[res$id]] <- list(list(kind = "console",
                                         text = utils::capture.output(print(res$value))))
      }
    }
    new_ids <- if (length(g$nodes) > n_before) {
      names(g$nodes)[(n_before + 1L):length(g$nodes)]
    } else {
      character(0)
    }
    # statement comments (and step comments whose step is not a node) caption the
    # statement's last output node, or else its final node
    left <- cm$by_stmt[[as.character(i)]]
    for (k in names(cm$key_stmt)) {
      if (cm$key_stmt[[k]] == i && is.null(g$used[[k]])) left <- c(left, cm$by_key[[k]])
    }
    if (length(left)) {
      with_out <- intersect(new_ids, names(g$outputs))
      target <- if (length(with_out)) with_out[length(with_out)] else res$id
      old <- g$nodes[[target]]$comment
      g$nodes[[target]]$comment <- paste(c(if (nzchar(old)) old, left), collapse = " ")
    }
    if (echo && execute) {
      .echo(g, unique(c(new_ids, if (res$id %in% names(g$outputs)) res$id)), show_plots)
    }
  }
  .finalize(g)
}
