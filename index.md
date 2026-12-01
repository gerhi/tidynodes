# tidynodes

tidynodes draws R scripts and tidy pipelines as node-based workflow
diagrams, in the spirit of KNIME: one node per step, coloured by what it
does, with status lights, data sizes on the arrows and previews of what
the script produces. Diagrams are rendered with
[Mermaid](https://mermaid.js.org).

![A script drawn by tidynodes: data steps, models, and output cards for
a plot, a Word table, console output and a CSV
file](reference/figures/readme_executed.png)

A script drawn by tidynodes: data steps, models, and output cards for a
plot, a Word table, console output and a CSV file

## Installation

tidynodes is not on CRAN yet. Install it from GitHub:

``` r

# install.packages("pak")
pak::pak("gerhi/tidynodes")
```

To also install the getting-started guide (vignette) and all optional
packages used in the examples:

``` r

# install.packages("remotes")
remotes::install_github("gerhi/tidynodes", build_vignettes = TRUE, dependencies = TRUE)
vignette("tidynodes")
```

The guide is also available on the [package
website](https://gerhi.github.io/tidynodes/articles/tidynodes.html).

**Requirements:** R 4.1 or newer. tidynodes itself only needs the
[jsonlite](https://cran.r-project.org/package=jsonlite) package.
Previews of plots and tables use the packages your scripts already use
(e.g. ggplot2, modelsummary).

**Offline use:** diagrams are drawn by the Mermaid JavaScript library,
which is loaded from the internet when you view a diagram. To work
offline, download it once:

``` r

tidynodes::tn_download_mermaid()
```

From then on, diagrams use this copy, and reports are self-contained
files.

## Quick start

``` r

library(tidynodes)

# the example script that comes with the package
script <- system.file("examples", "analysis.R", package = "tidynodes")

g <- tn_graph(script)   # parse only: nothing is run
g                       # table of nodes
tn_view(g)              # diagram in the RStudio/Positron viewer
```

For your own scripts:

``` r

g <- tn_graph("my_analysis.R")                   # without running the code
g <- tn_graph("my_analysis.R", execute = TRUE)   # runs the script step by step
tn_report(g, "my_analysis_report.html")          # diagram + all outputs as HTML
```

Note that `execute = TRUE` really runs your script, including any files
it writes.

## Two ways to build a graph

**Without running anything.**
[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
parses a script and builds the graph from the code alone. Nothing is
executed, no files are touched and the data do not have to exist. Every
node is yellow (“not executed”), and the outputs the script would
produce show up as dashed placeholders.

![The same script, parsed only: all nodes yellow, outputs as dashed
placeholders](reference/figures/readme_static.png)

The same script, parsed only: all nodes yellow, outputs as dashed
placeholders

**By running the script.** With `execute = TRUE` the script runs
statement by statement. Nodes turn green (ran), red (error) or stay
yellow (not run because an earlier step failed), the arrows show rows ×
columns, and outputs are captured.

![An executed pipeline with a typo: the failing step is red, everything
after it stays yellow](reference/figures/readme_error.png)

An executed pipeline with a typo: the failing step is red, everything
after it stays yellow

## Comments that caption outputs

Comments starting with `#@` are rendered:

- on their own line above a statement, they caption that statement’s
  output;
- inside a pipeline or at the end of a line, they belong to that step.

``` r

#@ Figure 1: Mean sepal length by species
flowers |>
  group_by(Species) |>
  summarise(mean_len = mean(Sepal.Length)) |>
  ggplot(aes(Species, mean_len)) +
  geom_col()

write_csv(flowers, "flowers_clean.csv")  #@ Cleaned data for the app
```

When the script runs, each output is printed to the console or terminal
under its comment:

    ── Figure 1: Mean sepal length by species ────────────────── n6 · Plot ──
      [plot] preview stored for tn_view()/tn_report()
    ── Table 2: Regression models ────────────────────── n9 · Model Summary ──
      [file] table2.docx (… kB)
    ── Model check in the console ─────────────────────────── n10 · Console ──
    Call:
    lm(formula = Sepal.Length ~ Petal.Length + Species, data = flowers)
    …
    ── Cleaned data for the app ───────────────────────── n11 · File Writer ──
      [file] flowers_clean.csv (… kB)

This also works from a terminal:

``` sh
Rscript -e 'tidynodes::tn_report(tidynodes::tn_graph("analysis.R", execute = TRUE), "report.html")'
```

## Outputs

With `execute = TRUE`, tidynodes recognises

- **plots** from ggplot2 (thumbnail in the diagram, full size in the
  report) and base R graphics;
- **tables** from modelsummary (tinytable), gt, knitr/kableExtra,
  flextable and huxtable;
- **files written to disk** by any function, e.g. `write_csv()`,
  [`saveRDS()`](https://rdrr.io/r/base/readRDS.html), `ggsave()` or
  `modelsummary(output = "table.docx")`, with a preview of text files
  and images;
- **console output** from
  [`print()`](https://rdrr.io/r/base/print.html),
  [`summary()`](https://rdrr.io/r/base/summary.html) and statements
  whose result is printed.

## Viewing and sharing

- `tn_view(g)` opens the diagram in the RStudio/Positron viewer.
- `tn_report(g, "report.html")` writes an HTML file: the diagram on top
  and every output in full below it, each headed by its `#@` comment.
  Clicking a preview card jumps to the output. After
  [`tn_download_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_download_mermaid.md),
  the report is self-contained and also opens offline.
- `tn_mermaid(g)` returns the Mermaid code, e.g. for
  <https://mermaid.live>. Use `tn_mermaid(g, thumbnails = FALSE)` for
  portable code: Mermaid refuses code longer than 50,000 characters by
  default.

Single pipelines work the same way with
[`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md):

``` r

tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE) |> tn_view()
```

## Extending

Functions tidynodes does not know are drawn as grey nodes. Use
[`tn_register()`](https://gerhi.github.io/tidynodes/reference/tn_register.md)
to give them a name, colour and icon, and the `tidynodes.handlers`
option to recognise further output types. See the article [Extending
tidynodes](https://gerhi.github.io/tidynodes/articles/extending.html).

## Status and limitations

tidynodes is experimental, and the API may change. Known limitations:

- `#@` comments inside pipelines are matched to steps by counting calls
  of the same function in source order. Directly nested calls of the
  same function can confuse this.
- Without execution, files are only recognised from literal file names
  such as `"results.csv"`, not from paths built with
  [`file.path()`](https://rdrr.io/r/base/file.path.html) or `here()`.
- Base R graphics are only captured when no graphics device is open (as
  under `Rscript`).
- Messages (e.g. from dplyr) are suppressed and not shown as outputs.

Planned next steps: an explorable report (click a node for a data
preview), then a live explorer connected to the R session.

## Feedback

Bug reports and ideas are welcome as
[issues](https://github.com/gerhi/tidynodes/issues). If a function you
use is drawn as a grey node, tell us the package and function name.

## Related packages

[dtrackr](https://cran.r-project.org/package=dtrackr) documents data
pipelines as flowcharts, [flow](https://cran.r-project.org/package=flow)
draws the logic of functions and scripts, and
[DiagrammeR](https://cran.r-project.org/package=DiagrammeR) draws graphs
from R.

## Acknowledgements

KNIME® is a registered trademark of KNIME AG. tidynodes is an
independent project and is not affiliated with or endorsed by KNIME AG.

Diagrams are drawn with [Mermaid](https://github.com/mermaid-js/mermaid)
(MIT licence), loaded from [jsDelivr](https://www.jsdelivr.com).

## Code of Conduct

Please note that this project is released with a [Contributor Code of
Conduct](https://github.com/gerhi/tidynodes/blob/main/.github/CODE_OF_CONDUCT.md).
By contributing, you agree to abide by its terms.
