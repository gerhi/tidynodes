# Changelog

## tidynodes (development version)

## tidynodes 0.1.0

- First version, developed from a prototype.
- [`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
  builds the graph of a script, either from the code alone
  (`execute = FALSE`, the default) or by running it (`execute = TRUE`).
- [`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md)
  does the same for a single pipeline.
- `#@` comments caption outputs in the diagram, in reports and in the
  console.
- Output previews for ‘ggplot2’ plots, tables
  (‘modelsummary’/‘tinytable’, ‘gt’, ‘kableExtra’, ‘flextable’,
  ‘huxtable’), base R graphics, files written to disk and console
  output.
- [`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md),
  [`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)
  and
  [`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md)
  render graphs.
- Mermaid is loaded from the jsDelivr CDN; tn_download_mermaid() stores
  a local copy for offline use and self-contained reports
- [`tn_register()`](https://gerhi.github.io/tidynodes/reference/tn_register.md)
  and the `tidynodes.handlers` option extend the package.
