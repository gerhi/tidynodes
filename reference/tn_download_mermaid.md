# Download Mermaid for offline use

Diagrams are drawn by the 'Mermaid' JavaScript library. By default,
[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md)
and
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)
load it from the jsDelivr CDN, so viewing a diagram needs an internet
connection. `tn_download_mermaid()` downloads the library once into the
user cache directory. From then on,
[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md)
and
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)
embed this copy: diagrams also work offline and reports are
self-contained files of about 3.5 MB.

## Usage

``` r
tn_download_mermaid(
  version = NULL,
  dir = tools::R_user_dir("tidynodes", "cache")
)
```

## Arguments

- version:

  Mermaid version to download. `NULL` (default) uses the version
  tidynodes was tested with.

- dir:

  Directory to store the file in.

## Value

The path of the downloaded file, invisibly.

## Details

To go back to the CDN, delete the file (its path is returned) or set
`options(tidynodes.mermaid_js = "cdn")`.

## See also

[`tn_view()`](https://gerhi.github.io/tidynodes/reference/tn_view.md),
[`tn_report()`](https://gerhi.github.io/tidynodes/reference/tn_report.md)

## Examples

``` r
if (interactive()) {
  tn_download_mermaid()
}
```
