# Mermaid code for a graph

Renders a graph as Mermaid flowchart code with KNIME-style nodes: a
name, a coloured icon, status lights and the step's arguments. Outputs
are linked to preview cards with a dotted line. Styling travels inside
the code, so it can be pasted into any Mermaid renderer (for example
<https://mermaid.live>).

## Usage

``` r
tn_mermaid(
  graph,
  direction = c("LR", "TB"),
  max_chars = 40,
  edge_labels = TRUE,
  previews = TRUE,
  thumbnails = TRUE
)
```

## Arguments

- graph:

  A `tn_graph` object from
  [`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
  or
  [`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md).

- direction:

  Layout direction: `"LR"` (left to right) or `"TB"` (top to bottom).

- max_chars:

  Maximum length of the argument text under a node.

- edge_labels:

  Show data dimensions on the arrows (executed graphs only).

- previews:

  Draw preview cards for outputs.

- thumbnails:

  Embed plot thumbnails in the preview cards.

## Value

A character string of class `tn_mermaid`.

## Details

Mermaid refuses code longer than 50,000 characters by default. Plot
thumbnails make the code much longer, so use `thumbnails = FALSE` for
portable code.
[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md)
and
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)
raise the limit.

## See also

[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md),
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)

## Examples

``` r
g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3))
code <- tn_mermaid(g)
substr(code, 1, 60)
#> ---
#> config:
#>   theme: base
#>   themeVariables:
#>     fontFamily: 
```
