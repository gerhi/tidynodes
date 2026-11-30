# Extending tidynodes

``` r

library(tidynodes)
```

tidynodes knows how to draw common functions from base R, ‘dplyr’,
‘tidyr’, ‘readr’, ‘ggplot2’ and ‘modelsummary’. Everything else is drawn
as a grey node named after the function. This article shows how to
change that.

## Registering functions

[`tn_register()`](https://gerhi.github.io/tidynodes/reference/tn_register.md)
sets the label, colour and icon of a function and tells tidynodes which
arguments carry data:

``` r

tn_register("clean_names", "Column Renamer", category = "manip", icon = "columns")
tn_pipe(raw_data |> clean_names())
#> <tn_graph> static (not executed), 2 nodes, 1 edges, 0 outputs
#>  id           name annotation status dims comment
#>  n1       raw_data   R object      y             
#>  n2 Column Renamer                 y
```

Categories set the colour:

| Category | Colour | Used for                      |
|----------|--------|-------------------------------|
| `source` | orange | reading data                  |
| `manip`  | yellow | transforming data             |
| `viz`    | blue   | plots, tables, console output |
| `sink`   | red    | writing files                 |
| `model`  | green  | fitting models                |
| `other`  | grey   | everything else               |

Available icons: `table`, `funnel`, `columns`, `fx`, `sigma`, `sort`,
`join`, `stack`, `pivot`, `plot`, `grid`, `console`, `disk`, `model` and
`gear`.

Data inputs are found by argument name first (`args`), then by position.
Use `inputs = 2` for joins, `inputs = Inf` for functions that take any
number of data frames, and `inputs = 0` for functions that create data:

``` r

tn_register("read_qualtrics", "Survey Reader", category = "source", icon = "table",
            inputs = 0)
tn_register("merge_waves", "Joiner (waves)", category = "manip", icon = "join",
            inputs = Inf)
tn_pipe(merge_waves(read_qualtrics("wave1.csv"), read_qualtrics("wave2.csv")))
#> <tn_graph> static (not executed), 3 nodes, 2 edges, 0 outputs
#>  id           name  annotation status dims comment
#>  n1  Survey Reader "wave1.csv"      y             
#>  n2  Survey Reader "wave2.csv"      y             
#>  n3 Joiner (waves)                  y
```

If a function takes several models or data frames as a list, as
`modelsummary(list(m1, m2))` does, use `expand_list = TRUE` to draw one
input per list element.

Registrations last for the R session. To use them in every session, put
them in your `.Rprofile` or at the top of your script.

## Recognising further outputs

When a graph is built with `execute = TRUE`, every step’s value is
offered to a list of handlers. The first handler whose `detect()`
function returns `TRUE` creates the preview. Files written to disk, base
R graphics and console output are detected separately.

A handler is a list with a `kind` (`"plot"` or `"table"`), a `detect()`
function and a `render()` function. `render()` returns any of `thumb`
and `full` (base64-encoded PNG images), `text` (lines shown in the
preview card), `html` (shown in the report) and `label`.

For example, to show ‘gtsummary’ tables in the report via ‘gt’:

``` r

gtsummary_handler <- list(
  kind = "table",
  detect = function(v) inherits(v, "gtsummary"),
  render = function(v, thumbnails) {
    list(
      label = "gtsummary table",
      html = as.character(gt::as_raw_html(gtsummary::as_gt(v)))
    )
  }
)
options(tidynodes.handlers = c(tn_handlers(), list(gtsummary = gtsummary_handler)))
```

Handlers are tried in order, so put more specific handlers first if they
could also match a default handler.

## Comment marker

`#@` was chosen because it is rarely used otherwise. Use the `marker`
argument of
[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
to choose another prefix, e.g. `marker = "#>>"`.
