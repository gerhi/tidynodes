# How calls are drawn as nodes ------------------------------------------------

.verb <- function(node, category, icon, inputs = 1, args = c(".data", "data"),
                  expand_list = FALSE) {
  list(node = node, category = category, icon = icon, inputs = inputs, args = args,
       expand_list = expand_list)
}

.reg <- function(fns, ...) stats::setNames(rep(list(.verb(...)), length(fns)), fns)

.default_verbs <- function() {
  c(
    # sources
    .reg(c("read_csv", "read_csv2", "read_tsv", "read_delim", "read.csv", "read.csv2",
           "read_excel", "read_xlsx", "read_xls", "read_sav", "read_dta", "read_sas",
           "read_rds", "readRDS", "read_parquet", "fread", "tibble", "tribble",
           "data.frame"),
         "File Reader", "source", "table", inputs = 0),
    # rows
    .reg("filter", "Row Filter", "manip", "funnel"),
    .reg(c("slice", "slice_head", "slice_tail", "slice_sample", "slice_min", "slice_max"),
         "Row Slicer", "manip", "funnel"),
    .reg("distinct", "Duplicate Row Filter", "manip", "funnel"),
    .reg("drop_na", "Missing Value", "manip", "funnel"),
    .reg("arrange", "Sorter", "manip", "sort"),
    .reg("[", "Subset", "manip", "funnel", args = "x"),
    .reg(c("$", "[["), "Column Extractor", "manip", "columns", args = "x"),
    # columns
    .reg("select", "Column Filter", "manip", "columns"),
    .reg("rename", "Column Renamer", "manip", "columns"),
    .reg("relocate", "Column Resorter", "manip", "columns"),
    .reg(c("mutate", "transmute"), "Column Expressions", "manip", "fx"),
    .reg("separate", "Cell Splitter", "manip", "columns"),
    .reg("unite", "Column Combiner", "manip", "columns"),
    # grouping, aggregation, reshaping
    .reg("group_by", "Grouping", "manip", "sigma"),
    .reg(c("summarise", "summarize"), "Aggregation", "manip", "sigma"),
    .reg(c("count", "tally"), "Value Counter", "manip", "sigma"),
    .reg("ungroup", "Ungroup", "manip", "sigma"),
    .reg("pivot_longer", "Unpivot", "manip", "pivot"),
    .reg("pivot_wider", "Pivot", "manip", "pivot"),
    # combining
    .reg("left_join",  "Joiner (left)",  "manip", "join", inputs = 2, args = c("x", "y")),
    .reg("right_join", "Joiner (right)", "manip", "join", inputs = 2, args = c("x", "y")),
    .reg("inner_join", "Joiner (inner)", "manip", "join", inputs = 2, args = c("x", "y")),
    .reg("full_join",  "Joiner (full)",  "manip", "join", inputs = 2, args = c("x", "y")),
    .reg(c("semi_join", "anti_join"), "Reference Row Filter", "manip", "join",
         inputs = 2, args = c("x", "y")),
    .reg("bind_rows", "Concatenate", "manip", "stack", inputs = Inf, args = character(0)),
    .reg("bind_cols", "Column Appender", "manip", "stack", inputs = Inf,
         args = character(0)),
    # models
    .reg(c("lm", "glm", "lmer", "glmer", "aov"), "Model Learner", "model", "model",
         args = "data"),
    # outputs: plots, tables, console
    .reg(c("plot", "hist", "barplot", "boxplot", "pairs", "image", "matplot", "qqnorm",
           "mosaicplot", "heatmap", "stripchart", "dotchart", "pie"),
         "Plot (base R)", "viz", "plot", args = c("x", "height", "formula")),
    .reg(c("modelsummary", "msummary"), "Model Summary", "viz", "grid",
         inputs = Inf, args = "models", expand_list = TRUE),
    .reg(c("datasummary", "datasummary_skim", "datasummary_balance",
           "datasummary_correlation", "datasummary_crosstab", "datasummary_df"),
         "Data Summary", "viz", "grid", args = "data"),
    .reg("modelplot", "Coefficient Plot", "viz", "plot", inputs = Inf, args = "models",
         expand_list = TRUE),
    .reg(c("tt", "gt", "kable", "kbl", "flextable", "datatable"), "Table View", "viz",
         "grid", args = c("x", "data")),
    .reg(c("summary", "print", "glimpse", "str", "cat"), "Console", "viz", "console",
         args = c("object", "x")),
    # writers (files are also detected generically; this only sets the look)
    .reg(c("write_csv", "write_csv2", "write_tsv", "write_delim", "write.csv",
           "write.csv2", "write.table", "write_rds", "write_xlsx", "write.xlsx",
           "write_sav", "write_dta", "write_parquet", "write_feather", "fwrite",
           "write_json", "export"),
         "File Writer", "sink", "disk", args = c("x", "df", "data")),
    .reg("saveRDS", "File Writer", "sink", "disk", args = "object"),
    .reg("save", "File Writer", "sink", "disk", inputs = Inf, args = character(0)),
    .reg("writeLines", "File Writer", "sink", "disk", args = "text"),
    .reg("ggsave", "Image Writer", "sink", "disk", args = "plot"),
    .reg(c("save_tt", "gtsave", "save_as_docx", "save_as_html"), "Table Writer", "sink",
         "disk", args = c("x", "data"))
  )
}

# Session registry; tn_register() modifies it.
.tn <- new.env(parent = emptyenv())
.tn$verbs <- .default_verbs()

.colors <- c(source = "#f2a03d", manip = "#f7dc6f", viz = "#6fa8dc",
             sink = "#e06c5a", model = "#8fce8f", other = "#cfcfcf")

# Simple glyphs on a 24x24 grid. Single quotes on purpose: they sit inside a
# double-quoted Mermaid label.
.icons <- c(
  table   = "<path d='M3 4h18v16H3z M5 9h14v2H5z M5 13h14v2H5z' fill-rule='evenodd'/>",
  funnel  = "<path d='M3 4h18l-7 8v6l-4 2v-8z'/>",
  columns = "<path d='M4 4h4v16H4z M10 4h4v16h-4z M16 4h4v16h-4z'/>",
  fx      = "<path d='M4 4h7v16H4z M16 7h2v4h4v2h-4v4h-2v-4h-4v-2h4z'/>",
  sigma   = "<path d='M5 4h14v3h-2V6H9.5l5 6-5 6H17v-1h2v3H5v-1.5l5.5-6.5L5 5.5z'/>",
  sort    = "<path d='M7 3l4 5H8v12H6V8H3z M17 21l-4-5h3V4h2v12h3z'/>",
  join    = "<path d='M9 5a7 7 0 1 0 0 14a7 7 0 1 0 0-14zm6 0a7 7 0 1 0 0 14a7 7 0 1 0 0-14z' fill-opacity='.6'/>",
  stack   = "<path d='M4 3h16v8H4z M4 13h16v8H4z'/>",
  pivot   = "<path d='M3 3h8v8H3z M13 13h8v8h-8z M14 4h3a3 3 0 0 1 3 3v2h2l-3 3-3-3h2V7h-4z'/>",
  plot    = "<path d='M3 20h18v1.5H3z M5 12h3v7H5z M10.5 7h3v12h-3z M16 10h3v9h-3z'/>",
  grid    = "<path d='M3 4h18v16H3z M5 6v3h6V6z M13 6v3h6V6z M5 11v3h6v-3z M13 11v3h6v-3z M5 16v2h6v-2z M13 16v2h6v-2z' fill-rule='evenodd'/>",
  console = "<path d='M3 4h18v16H3z M5.5 8.5l1.2-1.2L10.4 11l-3.7 3.7-1.2-1.2L8 11z M11 14h7v1.6h-7z' fill-rule='evenodd'/>",
  disk    = "<path d='M4 3h13l3 3v15H4z M7 4v5h9V4z M8 14h8v5H8z' fill-rule='evenodd'/>",
  model   = "<path d='M3 20L20 5l1.4 1.4L4.4 21.4z M6 9a2 2 0 1 0 .01 0z M11 15a2 2 0 1 0 .01 0z M17 13a2 2 0 1 0 .01 0z'/>",
  gear    = "<path d='M12 4a8 8 0 1 0 0 16a8 8 0 1 0 0-16z M12 9a3 3 0 1 0 0 6a3 3 0 1 0 0-6z' fill-rule='evenodd'/>"
)

#' Register how a function is drawn
#'
#' Tells tidynodes how calls to a function appear in the diagram: the node name,
#' its colour category, its icon and which arguments carry data into it.
#' Registrations last for the current R session. Functions that are not
#' registered are drawn as grey nodes named after the function.
#'
#' @param fn Function name as used in code, without package prefix, e.g.
#'   `"clean_names"`.
#' @param node Label shown above the node.
#' @param category Colour category: one of `"source"` (orange), `"manip"`
#'   (yellow), `"viz"` (blue), `"sink"` (red), `"model"` (green) or `"other"`
#'   (grey).
#' @param icon Icon name: one of `"table"`, `"funnel"`, `"columns"`, `"fx"`,
#'   `"sigma"`, `"sort"`, `"join"`, `"stack"`, `"pivot"`, `"plot"`, `"grid"`,
#'   `"console"`, `"disk"`, `"model"` or `"gear"`.
#' @param inputs Number of data inputs: `0` for sources, `1` for most steps, `2`
#'   for joins, `Inf` for functions that take any number of inputs.
#' @param args Names of arguments that carry data. They are checked before
#'   positional arguments.
#' @param expand_list If `TRUE`, a `list(...)` given as data argument is split
#'   into one input per element, as in `modelsummary(list(m1, m2))`.
#'
#' @return The registry entry, invisibly.
#' @seealso [tn_pipe()], [tn_graph()]
#' @examples
#' tn_register("clean_names", "Column Renamer", category = "manip", icon = "columns")
#' g <- tn_pipe(raw_data |> clean_names())
#' g$nodes[c("name", "category")]
#' @export
tn_register <- function(fn, node, category = "other", icon = "gear", inputs = 1,
                        args = c(".data", "data"), expand_list = FALSE) {
  stopifnot(is.character(fn), length(fn) == 1L, is.character(node), length(node) == 1L)
  category <- match.arg(category, names(.colors))
  icon <- match.arg(icon, names(.icons))
  .tn$verbs[[fn]] <- .verb(node, category, icon, inputs, args, expand_list)
  invisible(.tn$verbs[[fn]])
}
