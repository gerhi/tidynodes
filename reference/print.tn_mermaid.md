# Print Mermaid code

Prints the code so it can be copied, e.g. into <https://mermaid.live>.

## Usage

``` r
# S3 method for class 'tn_mermaid'
print(x, ...)
```

## Arguments

- x:

  A `tn_mermaid` object from
  [`tn_mermaid()`](https://gerhi.github.io/tidynodes/reference/tn_mermaid.md).

- ...:

  Ignored.

## Value

`x`, invisibly.

## Examples

``` r
tn_mermaid(tn_pipe(mtcars |> subset(mpg > 25)))
#> ---
#> config:
#>   theme: base
#>   themeVariables:
#>     fontFamily: Arial, sans-serif
#>     lineColor: '#555'
#>   flowchart:
#>     curve: linear
#>     padding: 2
#>   themeCSS: ".kn{display:flex;flex-direction:column;align-items:center;gap:3px;max-width:120px;font-family:Arial,sans-serif;white-space:normal}.kn-name{display:block;font-size:11px;font-weight:bold;color:#222;line-height:1.1;text-align:center;white-space:normal}.kn-icon{width:38px;height:38px;border-radius:5px;border:1px solid rgba(0,0,0,.35);display:flex;align-items:center;justify-content:center;box-shadow:1px 1px 2px rgba(0,0,0,.25)}.kn-icon svg,.kn-icon svg *{fill:#2b2b2b !important;stroke:none !important}.kn-tl{display:flex;gap:2px;align-items:center;background:#ddd;border:1px solid #999;border-radius:5px;padding:1px 3px}.kn-tl span{width:7px;height:7px;border-radius:50%;background:#bbb;display:inline-block}.kn-tl .r.on{background:#e33}.kn-tl .y.on{background:#fc0}.kn-tl .g.on{background:#3c3}.kn-tl .w{background:none;width:auto;height:auto;font-size:9px;line-height:9px;color:#b8860b}.kn-anno{display:block;font-size:9px;color:#555;font-family:monospace;text-align:center;line-height:1.15;white-space:normal;overflow-wrap:anywhere}.kn-note{display:block;font-size:9.5px;font-style:italic;color:#5a4a00;background:#fff6c2;border:1px solid #e3d27a;border-radius:3px;padding:2px 4px;line-height:1.2;white-space:normal;text-align:center}.kn-card{display:flex;flex-direction:column;gap:3px;align-items:flex-start;background:#fff;border:1px solid #c8c8c8;border-radius:4px;padding:5px;box-shadow:1px 1px 3px rgba(0,0,0,.15);max-width:215px;white-space:normal;font-family:Arial,sans-serif}.kn-cap{display:block;font-size:10.5px;font-weight:bold;color:#333;line-height:1.2;white-space:normal;text-align:left}.kn-card img{object-fit:contain;background:#fff;border:1px solid #eee}.kn-pre{display:block;font-family:monospace;font-size:8.5px;color:#333;background:#f6f6f6;border-radius:3px;padding:3px 4px;white-space:pre;text-align:left;line-height:1.3}.kn-file{display:block;font-family:monospace;font-size:9.5px;color:#333;text-align:left}.kn-file svg path{fill:#777 !important;stroke:none !important}.kn-card.pl{border-style:dashed;box-shadow:none;background:#fcfcfc}.kn-ph{display:block;font-size:9.5px;color:#888;font-style:italic;text-align:left}a.kn-link,a.kn-link:hover{text-decoration:none;color:inherit;display:inline-block}.edgeLabel,.edgeLabel p,.edgeLabel span{font-size:10px !important;color:#666 !important;background:#fff !important;font-family:monospace}.edgeLabel rect{fill:#fff !important;opacity:1}"
#> ---
#> flowchart LR
#>   n1["<span class='kn' title='mtcars'><span class='kn-name'>mtcars</span><span class='kn-icon' style='background:#f2a03d'><svg width='22' height='22' viewBox='0 0 24 24'><path d='M3 4h18v16H3z M5 9h14v2H5z M5 13h14v2H5z' fill-rule='evenodd'/></svg></span><span class='kn-tl'><span class='r'></span><span class='y on'></span><span class='g'></span></span><span class='kn-anno'>R object</span></span>"]:::bare
#>   n2["<span class='kn' title='subset(mpg &gt; 25)'><span class='kn-name'>subset</span><span class='kn-icon' style='background:#cfcfcf'><svg width='22' height='22' viewBox='0 0 24 24'><path d='M12 4a8 8 0 1 0 0 16a8 8 0 1 0 0-16z M12 9a3 3 0 1 0 0 6a3 3 0 1 0 0-6z' fill-rule='evenodd'/></svg></span><span class='kn-tl'><span class='r'></span><span class='y on'></span><span class='g'></span></span><span class='kn-anno'>mpg &gt; 25</span></span>"]:::bare
#>   n1 --> n2
#>   classDef bare fill:none,stroke:none
```
