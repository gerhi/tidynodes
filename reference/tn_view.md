# Show a graph in the viewer

Opens the diagram in the RStudio/Positron viewer pane, or in the browser
when no viewer is available.

## Usage

``` r
tn_view(graph, mermaid_js = NULL, ...)
```

## Arguments

- graph:

  A `tn_graph` object from
  [`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
  or
  [`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md).

- mermaid_js:

  Where the Mermaid library comes from. `NULL` (default): the copy saved
  by
  [`tn_download_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_download_mermaid.md)
  if there is one, otherwise the jsDelivr CDN (needs internet). Can also
  be `"cdn"`, the path of a local `mermaid.min.js` file (embedded into
  the page) or the URL of one. The default can be changed with
  `options(tidynodes.mermaid_js = ...)`.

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
