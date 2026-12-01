# Getting started with tidynodes

tidynodes turns R scripts and tidy pipelines into node-based workflow
diagrams in the spirit of KNIME. Every step becomes a node with a name,
a coloured icon and status lights; arrows show how data flow from step
to step; outputs such as plots, tables and files get preview cards.

``` r

library(tidynodes)
```

## An example script

The package ships a small analysis script. It filters `iris`, draws a
plot, fits two models, writes a regression table to Word, prints a model
summary and saves the cleaned data:

    library(dplyr)
    library(ggplot2)
    library(readr)
    library(modelsummary)

    #@ Drop setosa, add petal ratio
    flowers <- iris |>
      filter(Species != "setosa") |>
      mutate(ratio = Petal.Length / Petal.Width)

    #@ Figure 1: Mean sepal length by species
    flowers |>
      group_by(Species) |>
      summarise(mean_len = mean(Sepal.Length)) |>
      ggplot(aes(Species, mean_len)) +
      geom_col()

    m1 <- lm(Sepal.Length ~ Petal.Length, data = flowers)
    m2 <- lm(Sepal.Length ~ Petal.Length + Species, data = flowers)

    #@ Table 2: Regression models
    modelsummary(list(m1, m2), output = "table2.docx")

    #@ Model check in the console
    summary(m2)

    write_csv(flowers, "flowers_clean.csv")  #@ Cleaned data for the app

## Building the graph without running the code

By default,
[`tn_graph()`](https://gerhi.github.io/tidynodes/reference/tn_graph.md)
only parses the script. Nothing is run, so this is safe and fast and
works even when the data or packages are missing.

``` r

g <- tn_graph(script)
g
#> <tn_graph> static (not executed), 11 nodes, 11 edges, 4 outputs
#>   id               name                            annotation status dims
#>   n1               iris                              R object      y     
#>   n2         Row Filter                   Species != "setosa"      y     
#>   n3 Column Expressions      ratio = Petal.Length/Petal.Width      y     
#>   n4           Grouping                               Species      y     
#>   n5        Aggregation         mean_len = mean(Sepal.Length)      y     
#>   n6               Plot                              geom_col      y     
#>   n7      Model Learner           Sepal.Length ~ Petal.Length      y     
#>   n8      Model Learner Sepal.Length ~ Petal.Length + Species      y     
#>   n9      Model Summary                output = "table2.docx"      y     
#>  n10            Console                                            y     
#>  n11        File Writer                   "flowers_clean.csv"      y     
#>                                 comment
#>                                        
#>                                        
#>            Drop setosa, add petal ratio
#>                                        
#>                                        
#>  Figure 1: Mean sepal length by species
#>                                        
#>                                        
#>              Table 2: Regression models
#>              Model check in the console
#>                Cleaned data for the app
```

Every node is “not executed” (status `y`, a yellow light). Outputs are
inferred from the code: plot and table functions, writer functions with
a literal file name, console functions such as
[`summary()`](https://rdrr.io/r/base/summary.html), and statements whose
result is not assigned.

`tn_view(g)` shows the diagram in the viewer pane:

![](figures/readme_static.png)

## Building the graph by running the code

With `execute = TRUE`, the script runs statement by statement in a fresh
environment. Each step is executed once; its result feeds the next step.

``` r

g <- tn_graph(script, execute = TRUE)
tn_view(g)
```

![](figures/readme_executed.png)

Running the example script writes `table2.docx` and `flowers_clean.csv`
into the working directory, just as running it with
[`source()`](https://rdrr.io/r/base/source.html) would.

When a step fails, its light turns red and every step that depends on it
stays yellow. The error message is shown when hovering over the node and
is listed at the top of the report.

![](figures/readme_error.png)

## Comments that caption outputs

Comments starting with `#@` are rendered. Above a statement they caption
the statement’s output (or its last step, if it has none); inside a
pipeline or at the end of a line they belong to that step.

While the script runs, every output is echoed to the console, headed by
its comment. A small example with base R only:

``` r

code <- "
#@ Cars with more than 25 mpg
efficient <- mtcars |> subset(mpg > 25)

#@ Fuel economy of efficient cars
summary(efficient$mpg)
"
g2 <- tn_graph(text = code, execute = TRUE)
#> ── Fuel economy of efficient cars ────────────────────────────── n4 · Console ──
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   26.00   28.07   30.40   30.07   31.90   33.90
```

The graph records status, data dimensions and comments for every node:

``` r

g2$nodes[c("id", "name", "status", "dims", "comment")]
#>   id             name status    dims                        comment
#> 1 n1           mtcars      g 32 × 11                               
#> 2 n2           subset      g  6 × 11     Cars with more than 25 mpg
#> 3 n3 Column Extractor      g                                       
#> 4 n4          Console      g         Fuel economy of efficient cars
```

Use `echo = FALSE` to run quietly and `marker` to choose another comment
prefix.

## Outputs

When executing, tidynodes recognises

- ‘ggplot2’ plots and base R graphics,
- tables from ‘modelsummary’ (via ‘tinytable’), ‘gt’,
  ‘knitr’/‘kableExtra’, ‘flextable’ and ‘huxtable’,
- files written to disk by any function,
- console output.

## Viewing and sharing

- `tn_view(g)` opens the diagram in the RStudio/Positron viewer.
- `tn_report(g, "report.html")` writes an HTML report with the diagram
  and every output in full. Clicking a preview card jumps to its output.
- `tn_mermaid(g)` returns the Mermaid code, for example to paste into
  <https://mermaid.live>. Use `thumbnails = FALSE` to keep it below
  Mermaid’s default limit of 50,000 characters.

``` r

report <- tn_report(g2, tempfile(fileext = ".html"), open = FALSE, mermaid_js = "cdn")
file.exists(report)
#> [1] TRUE
```

Diagrams are drawn by the ‘Mermaid’ JavaScript library, which is loaded
from the internet when a diagram is shown. To work offline, download it
once with
[`tn_download_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_download_mermaid.md).
From then on,
[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md)
and
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)
embed this copy, and reports become self-contained files that open
without an internet connection.

## Single pipelines

[`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md)
builds the graph of a single pipeline:

``` r

tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE)
#> <tn_graph> executed, 3 nodes, 2 edges, 0 outputs
#>  id   name annotation status    dims comment
#>  n1 mtcars   R object      g 32 × 11        
#>  n2 subset   mpg > 25      g  6 × 11        
#>  n3   head          3      g  3 × 11
```

## Using tidynodes on your own scripts

A good order of steps:

1.  Look at the structure first, without running anything:

    ``` r

    g <- tn_graph("my_analysis.R")
    tn_view(g)
    ```

2.  Add `#@` comments above the statements that produce figures, tables
    and files you care about,
    e.g. `#@ Figure 2: Response times by condition`.

3.  Run the script through tidynodes and write a report:

    ``` r

    g <- tn_graph("my_analysis.R", execute = TRUE)
    tn_report(g, "my_analysis_report.html")
    ```

    The script runs in a fresh environment, in the current working
    directory. Files it writes end up where they would with
    [`source()`](https://rdrr.io/r/base/source.html).

4.  Functions shown as grey nodes can be given a name, colour and icon
    with
    [`tn_register()`](https://gerhi.github.io/tidynodes/reference/tn_register.md);
    see the article *Extending tidynodes*.

## From the terminal

The same works without opening R, e.g. at the end of an analysis or in a
scheduled job. Outputs are printed under their `#@` comments, and the
report is written to the given file:

``` sh
Rscript -e 'tidynodes::tn_report(tidynodes::tn_graph("my_analysis.R", execute = TRUE), "report.html")'
```

## Limitations

- `#@` comments inside pipelines are matched to steps by counting calls
  of the same function in source order; directly nested calls of the
  same function can confuse this.
- Without execution, files are only recognised from literal file names
  such as `"results.csv"`.
- Base R graphics are only captured when no graphics device is open, as
  under `Rscript`.
- Messages, e.g. from ‘dplyr’, are suppressed and not shown as outputs.
