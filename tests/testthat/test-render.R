test_that("mermaid code contains nodes, edges and escaped labels", {
  g <- tn_pipe(df |> filter(x < 3 & y == "a"))
  m <- tn_mermaid(g)
  expect_s3_class(m, "tn_mermaid")
  expect_match(m, "flowchart LR", fixed = TRUE)
  expect_match(m, "n1 --> n2", fixed = TRUE)
  expect_match(m, "x &lt; 3 &amp; y == &quot;a&quot;", fixed = TRUE)
  expect_false(grepl("x < 3", m, fixed = TRUE))
})

test_that("output cards are linked with dotted edges", {
  g <- tn_graph(text = "write.csv(mtcars, \"out.csv\")")
  m <- tn_mermaid(g)
  expect_match(m, "n2 -.- n2_out", fixed = TRUE)
  expect_match(m, "out.csv", fixed = TRUE)
  expect_false(grepl("-.-", tn_mermaid(g, previews = FALSE), fixed = TRUE))
})

test_that("executed graphs label edges with dimensions", {
  g <- tn_pipe(mtcars |> head(3), execute = TRUE)
  expect_match(tn_mermaid(g), "32 \u00d7 11", fixed = TRUE)
  expect_false(grepl("32 \u00d7 11", tn_mermaid(g, edge_labels = FALSE), fixed = TRUE))
})

test_that("reports are written with a section per output", {
  g <- tn_pipe(mtcars |> subset(mpg > 25) |> print(), execute = TRUE)
  f <- tempfile(fileext = ".html")
  on.exit(unlink(f))
  tn_report(g, f, open = FALSE, mermaid_js = "cdn")
  html <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_match(html, "class='mermaid'", fixed = TRUE)
  expect_match(html, "id='out-n3'", fixed = TRUE)
})

test_that("a local Mermaid file is embedded, otherwise the CDN is used", {
  g <- tn_pipe(mtcars |> head(3))
  js <- tempfile(fileext = ".js")
  f <- tempfile(fileext = ".html")
  on.exit(unlink(c(js, f)))
  writeLines("/* fake mermaid */", js)

  tn_report(g, f, open = FALSE, mermaid_js = js)
  html <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_match(html, "fake mermaid", fixed = TRUE)

  tn_report(g, f, open = FALSE, mermaid_js = "cdn")
  html <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_match(html, "cdn.jsdelivr.net/npm/mermaid@", fixed = TRUE)
  expect_false(grepl("fake mermaid", html, fixed = TRUE))
})

test_that("a missing local Mermaid file gives a clear error", {
  g <- tn_pipe(mtcars |> head(3))
  expect_error(tn_report(g, tempfile(fileext = ".html"), open = FALSE,
                         mermaid_js = file.path(tempdir(), "no-such-file.js")),
               "not found")
})
