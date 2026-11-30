# Show a graph in the viewer

Opens the diagram in the RStudio/Positron viewer pane, or in the browser
when no viewer is available.

## Usage

``` r
tn_view(graph, mermaid_js = c("bundled", "cdn"), ...)
```

## Arguments

- graph:

  A `tn_graph` object from
  [`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
  or
  [`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md).

- mermaid_js:

  Where the Mermaid library comes from: `"bundled"` (the copy shipped
  with the package; works offline) or `"cdn"` (loaded from jsdelivr;
  needs internet).

- ...:

  Passed to
  [`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md),
  e.g. `direction = "TB"`.

## Value

The path of the temporary HTML file, invisibly.

## See also

[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md),
[`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md)

## Examples

``` r
if (interactive()) {
  tn_view(tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE))
}
```
