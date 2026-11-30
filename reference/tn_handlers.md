# Output handlers

When a graph is built with `execute = TRUE`, the value of every step is
offered to a list of handlers. The first handler whose `detect()`
returns `TRUE` turns the value into an output preview. The defaults
recognise 'ggplot2' plots and tables from 'tinytable' (the default
output of 'modelsummary'), 'gt', 'knitr'/'kableExtra', 'flextable' and
'huxtable'.

## Usage

``` r
tn_handlers()
```

## Value

A named list of handlers.

## Details

Files written to disk, base R graphics and console output are detected
separately and need no handler.

To add your own handlers, set the option `tidynodes.handlers` to a list
that extends `tn_handlers()`. Each handler is a list with

- `kind`: `"plot"` or `"table"`, which decides how the preview is drawn;

- `detect`: a function of the value returning `TRUE` or `FALSE`;

- `render`: a function `(value, thumbnails)` returning a list with any
  of `thumb` and `full` (base64-encoded PNG), `mime`, `text` (character
  lines), `html` (used by
  [`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md))
  and `label`.

## See also

[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)

## Examples

``` r
names(tn_handlers())
#> [1] "ggplot" "table" 

# recognise 'gtsummary' tables (shown by name only)
my_handlers <- c(tn_handlers(), list(gtsummary = list(
  kind = "table",
  detect = function(v) inherits(v, "gtsummary"),
  render = function(v, thumbnails) list(label = "gtsummary table")
)))
old <- options(tidynodes.handlers = my_handlers)
options(old)
```
