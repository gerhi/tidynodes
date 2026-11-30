# Print a tidynodes graph

Shows the mode, the number of nodes, edges and outputs, and a table of
the nodes.

## Usage

``` r
# S3 method for class 'tn_graph'
print(x, ...)
```

## Arguments

- x:

  A `tn_graph` object.

- ...:

  Ignored.

## Value

`x`, invisibly.

## Examples

``` r
tn_pipe(mtcars |> subset(mpg > 25))
#> <tn_graph> static (not executed), 2 nodes, 1 edges, 0 outputs
#>  id   name annotation status dims comment
#>  n1 mtcars   R object      y             
#>  n2 subset   mpg > 25      y             
```
