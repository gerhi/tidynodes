# Source of the bundled JavaScript

`inst/js/mermaid.min.js` is the minified build of mermaid 11.16.1. This
folder holds the readable (unminified) build of the same release,
`mermaid.js`, so that the source package contains a human-readable version
of all JavaScript. This folder is part of the source package only; it is not
installed.

* npm package: <https://www.npmjs.com/package/mermaid/v/11.16.1>
  (files `dist/mermaid.js` and `dist/mermaid.min.js`)
* original TypeScript sources: <https://github.com/mermaid-js/mermaid>,
  release tag `mermaid@11.16.1`
* licence: MIT (`inst/js/LICENSE-mermaid.txt`); bundled libraries and their
  licences are listed in `inst/COPYRIGHTS`.

## Updating

1. Download the new release, e.g. `npm pack mermaid@<version>`, and take
   `package/dist/mermaid.js` and `package/dist/mermaid.min.js`.
2. Copy `mermaid.min.js` to `inst/js/` and `mermaid.js` to this folder.
3. Check that the minified file does not contain the text `</script`; it is
   inlined into HTML pages.
4. Update the version in `inst/COPYRIGHTS`, this README and `NEWS.md`, and
   regenerate the licence list if the dependencies changed.
5. Run `devtools::check()` and look at a report in the browser.
