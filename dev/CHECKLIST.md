# Checklists

## 1. Check locally (before anything goes to GitHub)

- [ ] Replace the placeholder `maintainer@example.org` in `DESCRIPTION`
      and `.github/CODE_OF_CONDUCT.md`.
- [ ] Run `dev/check.R` step by step: document, try by hand, test, check,
      website preview, spelling.
- [ ] Goal of `devtools::check()`: 0 errors, 0 warnings, 0 notes.

## 2. Push to GitHub

Optional: create the repository as **private** first. GitHub Actions then run
R CMD check on Windows, macOS and Linux without anyone seeing the code; make
it public when everything is green.

```sh
git init -b main
git add .
git commit -m "Initial version of tidynodes"
gh repo create gerhi/tidynodes --private --source . --push   # or --public
```

- [ ] Actions tab: R-CMD-check green on all five configurations.
- [ ] After the first pkgdown run: Settings > Pages > deploy from branch
      `gh-pages`, folder `/ (root)`. (Pages for private repositories needs a
      paid plan; make the repository public first.)
- [ ] Add the website URL and topics (r, rstats, dplyr, workflow, mermaid,
      knime) in the repository's About box.

## 3. Release to CRAN

Run `dev/release.R` step by step. Before submitting:

- [ ] Real maintainer email (CRAN sends the confirmation link there);
      consider adding an ORCID to `Authors@R`.
- [ ] Repository public, pkgdown site online, all URLs reachable.
- [ ] Version bumped to 0.1.0 (`usethis::use_version("minor")`).
- [ ] Checks clean on win-builder, mac-builder and R-hub.
- [ ] `cran-comments.md` updated with the actual results.

## Updating the Mermaid version

1. Change `.mermaid_version` in `R/view.R`.
2. Look at a few diagrams and reports in the browser (styling relies on
   Mermaid's HTML labels), with and without `tn_download_mermaid()`.
3. Mention the new version in `NEWS.md`.
