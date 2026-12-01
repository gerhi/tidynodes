## Submission

This is a new release.

## R CMD check results

0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE
  New submission

<!-- Update the results above after running the checks in dev/release.R.
     List every remaining NOTE and explain it. -->

## Test environments

* local: <OS>, R <version>
* GitHub Actions: macOS, Windows, Ubuntu (R devel, release, oldrel-1)
* win-builder: R-devel
* mac-builder: R-release

## JavaScript

The package does not bundle any JavaScript. Diagrams are drawn by the
'mermaid' library, which the generated HTML pages load from the jsDelivr CDN.
For offline use, users can call `tn_download_mermaid()`, which downloads the
library on request into `tools::R_user_dir("tidynodes", "cache")`. Nothing is
downloaded in examples, tests or vignettes.

## Other notes

* Examples, tests and vignettes write only to `tempdir()`.
* Functions that open a viewer or browser are only called when
  `interactive()` in examples.
* Printing to the console in `tn_graph()` can be switched off with
  `echo = FALSE` and is off unless `execute = TRUE`.
