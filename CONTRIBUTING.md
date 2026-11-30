# Contributing to tidynodes

Thanks for your interest in improving tidynodes. Bug reports, ideas and
pull requests are all welcome.

## Reporting problems

Open an [issue](https://github.com/gerhi/tidynodes/issues) with a
minimal script that shows the problem, ideally using built-in data such
as `mtcars` or `iris`, and say whether you used `execute = TRUE` or
`FALSE`.

Many requests are about functions that are drawn as grey nodes. Please
name the package and function and say how you would like the node to
look (name, colour category, icon). You can try this yourself first with
[`tn_register()`](https://gerhi.github.io/tidynodes/reference/tn_register.md).

## Pull requests

1.  Fork the repository and create a branch for your change.
2.  Install the development dependencies:
    `pak::pak(c("devtools", "roxygen2", "testthat"))`.
3.  Make your change. Documentation lives in roxygen comments in `R/`;
    run `devtools::document()` to update `man/` and `NAMESPACE`.
4.  Add tests in `tests/testthat/` and run `devtools::test()`.
5.  Run `devtools::check()`; it should show no errors, warnings or new
    notes.
6.  Add a bullet to `NEWS.md` for user-visible changes.

## Where things are

| File | What it does |
|----|----|
| `R/registry.R` | how functions are drawn (names, colours, icons, data arguments) |
| `R/parse.R` | expression helpers: pipes, data arguments |
| `R/graph.R` | building nodes and edges, executing steps |
| `R/handlers.R` | recognising outputs (plots, tables, files) |
| `R/script.R` | scripts, `#@` comments, console echo |
| `R/mermaid.R` | Mermaid code and styling |
| `R/view.R` | viewer and HTML report |

## Code style

Follow the [tidyverse style guide](https://style.tidyverse.org).
Internal functions start with a dot. Keep R code ASCII-only; use `\u`
escapes for other characters.

## Code of Conduct

Please note that this project is released with a [Contributor Code of
Conduct](https://gerhi.github.io/tidynodes/CODE_OF_CONDUCT.md). By
contributing, you agree to abide by its terms.
