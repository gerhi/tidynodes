# Build a node graph from a single pipeline

Turns one pipeline, written with `|>` or `%>%`, into a graph of steps.
Use
[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
for whole scripts, including `#@` comments.

## Usage

``` r
tn_pipe(expr, execute = FALSE, thumbnails = TRUE, env = parent.frame())
```

## Arguments

- expr:

  A pipeline, e.g. `mtcars |> subset(mpg > 25)`. It is captured
  unevaluated.

- execute:

  If `FALSE` (default), the pipeline is only parsed. If `TRUE`, every
  step is run, which adds status lights, data dimensions and output
  previews.

- thumbnails:

  Store image thumbnails of plot outputs (only used with
  `execute = TRUE`).

- env:

  Environment in which the pipeline is evaluated.

## Value

A `tn_graph` object: a list with the data frames `nodes` and `edges`,
the list `outputs` and the flag `executed`.

## See also

[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md),
[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md),
[`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md)

## Examples

``` r
g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3))
g
#> <tn_graph> static (not executed), 3 nodes, 2 edges, 0 outputs
#>  id   name annotation status dims comment
#>  n1 mtcars   R object      y             
#>  n2 subset   mpg > 25      y             
#>  n3   head          3      y             

g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE)
g$nodes[c("name", "status", "dims")]
#>     name status    dims
#> 1 mtcars      g 32 × 11
#> 2 subset      g  6 × 11
#> 3   head      g  3 × 11
```
