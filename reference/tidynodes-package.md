# tidynodes: Node-Based Workflow Diagrams for Tidy R Code

Turns 'dplyr' and 'tidyr' pipelines and whole R scripts into node-based
workflow diagrams in the style of 'KNIME', rendered with 'Mermaid'.
Graphs can be built from the code alone or by executing the script step
by step, which adds status lights, data dimensions and previews of
outputs such as 'ggplot2' plots, 'modelsummary' tables, files written to
disk and console output. Special '#@' comments in a script are rendered
as captions of the outputs, in the diagram and in the console.

## See also

Useful links:

- <https://github.com/gerhi/tidynodes>

- <https://gerhi.github.io/tidynodes/>

- Report bugs at <https://github.com/gerhi/tidynodes/issues>

## Author

**Maintainer**: Gerrit Hirschfeld <gerrit@gerrithirschfeld.de>

Authors:

- Gerrit Hirschfeld <gerrit@gerrithirschfeld.de>

Other contributors:

- Knut Sveidqvist (Author of the bundled 'mermaid' JavaScript library)
  \[copyright holder\]

- Mermaid contributors (Bundled 'mermaid' JavaScript library, see
  inst/COPYRIGHTS) \[copyright holder\]
