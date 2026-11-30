---
name: Bug report
about: A diagram looks wrong, a step is missing, or a function errors
title: ''
labels: bug
assignees: ''
---

**What happened?**
A short description of the problem.

**Minimal example**
The smallest script or pipeline that shows the problem. If possible, use
built-in data such as `mtcars` or `iris`.

``` r
library(tidynodes)
g <- tn_graph(text = "
# your code here
")
g
```

**What did you expect?**

**Mode**
- [ ] `execute = FALSE` (parse only)
- [ ] `execute = TRUE` (run the script)

**Session info**
Please paste the output of `sessioninfo::session_info()` or `sessionInfo()`.
