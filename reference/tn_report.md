# Write an HTML report

Writes a single HTML file with the diagram on top and every output
below: full-size plots, tables, console output and links to files
written. Each output section is headed by its `#@` comment; clicking a
preview card in the diagram jumps to it. Failed steps are listed first.

## Usage

``` r
tn_report(
  graph,
  file,
  open = interactive(),
  mermaid_js = NULL,
  title = "tidynodes report",
  ...
)
```

## Arguments

- graph:

  A `tn_graph` object from
  [`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
  or
  [`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md).

- file:

  Path of the HTML file to write.

- open:

  Open the report in the browser afterwards.

- mermaid_js:

  Where the Mermaid library comes from; see
  [`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md).
  With a local copy (see
  [`tn_download_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_download_mermaid.md))
  the report is self-contained (about 3.5 MB) and works offline; with
  `"cdn"` it is small but needs internet to display.

- title:

  Title of the HTML page.

- ...:

  Passed to
  [`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md).

## Value

`file`, invisibly.

## See also

[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md),
[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)

## Examples

``` r
g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE)
out <- tn_report(g, tempfile(fileext = ".html"), open = FALSE, mermaid_js = "cdn")
file.exists(out)
#> [1] TRUE
```
