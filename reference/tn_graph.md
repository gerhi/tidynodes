# Build the node graph of an R script

Turns a whole script into a graph of steps. Pipelines become chains of
nodes, objects assigned in one statement and used in later ones connect
the statements, and steps that produce something (plots, tables, files,
console output) get a preview card.

## Usage

``` r
tn_graph(
  file = NULL,
  text = NULL,
  execute = FALSE,
  marker = "#@",
  echo = execute,
  thumbnails = TRUE,
  show_plots = interactive(),
  env = new.env(parent = globalenv())
)
```

## Arguments

- file:

  Path to an R script.

- text:

  Alternatively, the code as a character string.

- execute:

  Run the script (`TRUE`) or only parse it (`FALSE`, default).

- marker:

  Prefix of comments that are rendered.

- echo:

  Print outputs with their comments while running. Only used with
  `execute = TRUE`.

- thumbnails:

  Store image thumbnails of plots for the diagram.

- show_plots:

  When echoing, also draw plots on the current graphics device.

- env:

  Environment in which the script is run.

## Value

A `tn_graph` object: a list with the data frames `nodes` and `edges`,
the list `outputs` and the flag `executed`.

## Two modes

- `execute = FALSE` (default): the script is only parsed. Nothing is
  run, no files are touched and the data need not exist. Every node is
  "not executed" (yellow light). Outputs are inferred from the code:
  plot and table functions, writer functions with a literal file name
  such as `"results.csv"`, console functions such as
  [`summary()`](https://rdrr.io/r/base/summary.html), and statements
  whose result is not assigned. They are drawn as dashed placeholder
  cards.

- `execute = TRUE`: the statements are run in order in `env`. Nodes get
  a status light (green = ran, red = error, yellow = not run because an
  earlier step failed), arrows show the data dimensions, and outputs are
  captured: 'ggplot2' plots and tables via
  [`tn_handlers()`](https://gerhi.github.io/tidynodes/reference/tn_handlers.md),
  base R graphics, files written to disk and console output. With
  `echo = TRUE` every output is printed to the console or terminal under
  its `#@` comment.

## Comments

Comments starting with the marker (default `#@`) are rendered:

- on their own line above a statement, they caption that statement's
  output (or its last step, if it has none);

- inside a pipeline or at the end of a line, they belong to that step.

Comments are matched to steps by counting calls of the same function in
source order. This is reliable for piped code but can attach a comment
to the wrong step when calls of the same function are nested directly
inside each other.

## See also

[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md),
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md),
[`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md),
[`tn_pipe()`](https://gerhi.github.io/tidynodes/reference/tn_pipe.md)

## Examples

``` r
script <- system.file("examples", "analysis.R", package = "tidynodes")

# parse only: nothing is run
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

# run a small base R script
code <- "
#@ Cars with more than 25 mpg
efficient <- mtcars |> subset(mpg > 25)
summary(efficient$mpg)
"
g <- tn_graph(text = code, execute = TRUE)
#> ── Console ───────────────────────────────────────────────────── n4 · Console ──
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   26.00   28.07   30.40   30.07   31.90   33.90 
g$nodes[c("name", "status", "dims", "comment")]
#>               name status    dims                    comment
#> 1           mtcars      g 32 × 11                           
#> 2           subset      g  6 × 11 Cars with more than 25 mpg
#> 3 Column Extractor      g                                   
#> 4          Console      g                                   
```
