# Register how a function is drawn

Tells tidynodes how calls to a function appear in the diagram: the node
name, its colour category, its icon and which arguments carry data into
it. Registrations last for the current R session. Functions that are not
registered are drawn as grey nodes named after the function.

## Usage

``` r
tn_register(
  fn,
  node,
  category = "other",
  icon = "gear",
  inputs = 1,
  args = c(".data", "data"),
  expand_list = FALSE
)
```

## Arguments

- fn:

  Function name as used in code, without package prefix, e.g.
  `"clean_names"`.

- node:

  Label shown above the node.

- category:

  Colour category: one of `"source"` (orange), `"manip"` (yellow),
  `"viz"` (blue), `"sink"` (red), `"model"` (green) or `"other"` (grey).

- icon:

  Icon name: one of `"table"`, `"funnel"`, `"columns"`, `"fx"`,
  `"sigma"`, `"sort"`, `"join"`, `"stack"`, `"pivot"`, `"plot"`,
  `"grid"`, `"console"`, `"disk"`, `"model"` or `"gear"`.

- inputs:

  Number of data inputs: `0` for sources, `1` for most steps, `2` for
  joins, `Inf` for functions that take any number of inputs.

- args:

  Names of arguments that carry data. They are checked before positional
  arguments.

- expand_list:

  If `TRUE`, a `list(...)` given as data argument is split into one
  input per element, as in `modelsummary(list(m1, m2))`.

## Value

The registry entry, invisibly.

## See also

[`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md),
[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)

## Examples

``` r
tn_register("clean_names", "Column Renamer", category = "manip", icon = "columns")
g <- tn_pipe(raw_data |> clean_names())
g$nodes[c("name", "category")]
#>             name category
#> 1       raw_data   source
#> 2 Column Renamer    manip
```
