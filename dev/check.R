# Local checks before pushing to GitHub ----------------------------------------
#
# Open tidynodes.Rproj in RStudio (or the folder in Positron) and run this file
# step by step (Ctrl/Cmd + Enter). Nothing here publishes anything.

# 0. One-time setup -------------------------------------------------------------
install.packages(c("devtools", "roxygen2", "testthat", "pkgdown",
                   "urlchecker", "spelling"))
# Packages used by examples, tests, the vignette and the example script:
install.packages(c("cli", "dplyr", "ggplot2", "readr", "modelsummary",
                   "tinytable", "knitr", "rmarkdown"))

# 1. Help pages and NAMESPACE ---------------------------------------------------
# Regenerates man/*.Rd and NAMESPACE from the roxygen comments in R/.
# Afterwards, check with git (or by eye) what changed; differences should only
# be formatting.
devtools::document()

# 2. Try it by hand -------------------------------------------------------------
devtools::load_all()                       # loads the package from source

script <- system.file("examples", "analysis.R", package = "tidynodes")

g <- tn_graph(script)                      # static: nothing is run
g
tn_view(g)

old <- setwd(tempdir())                    # the example script writes 2 files
g2 <- tn_graph(script, execute = TRUE)     # echoes outputs with #@ comments
setwd(old)
tn_view(g2)
tn_report(g2, file.path(tempdir(), "report.html"))   # opens in the browser

tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE) |> tn_view()
cat(tn_mermaid(g, thumbnails = FALSE))     # paste into https://mermaid.live

# 3. Unit tests -----------------------------------------------------------------
devtools::test()

# 4. Full package check (R CMD check) -------------------------------------------
# Goal: 0 errors | 0 warnings | 0 notes
devtools::check()

# 5. Website preview (local only) -----------------------------------------------
pkgdown::build_site()                      # opens docs/index.html

# 6. Spelling and links ---------------------------------------------------------
spelling::spell_check_package()            # add real words to inst/WORDLIST
urlchecker::url_check()                    # GitHub URLs fail until you push
