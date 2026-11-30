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

## Bundled JavaScript

The package bundles the 'mermaid' JavaScript library (MIT licence) to draw
diagrams offline:

* `inst/js/mermaid.min.js` is the minified build that is installed.
* `tools/js-src/mermaid.js` is the readable build of the same release; it is
  part of the source package only. `tools/js-src/README.md` gives the
  upstream source and how to update.
* All libraries contained in the bundle, with their licences (MIT, ISC,
  BSD-3-Clause, Apache-2.0, MPL-2.0/Apache-2.0, Unlicense), are listed in
  `inst/COPYRIGHTS`; their licence texts are in `inst/js/licenses/`. The
  copyright holders of mermaid are listed in `Authors@R`.

## Other notes

* Examples, tests and vignettes write only to `tempdir()`.
* Functions that open a viewer or browser are only called when
  `interactive()` in examples.
* Printing to the console in `tn_graph()` can be switched off with
  `echo = FALSE` and is off unless `execute = TRUE`.
