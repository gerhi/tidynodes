test_that("static script graphs infer outputs and attach comments", {
  code <- paste(
    "#@ Cars plot",
    "mtcars |> subset(mpg > 20) |> plot()",
    "heavy <- mtcars |>",
    "  #@ only heavy cars",
    "  subset(wt > 3)",
    "write.csv(heavy, \"heavy.csv\")  #@ export",
    sep = "\n")
  g <- tn_graph(text = code)
  n <- g$nodes
  expect_false(g$executed)
  expect_true(all(n$status == "y"))
  expect_identical(n$comment[n$name == "Plot (base R)"], "Cars plot")
  expect_identical(n$comment[n$id == "n4"], "only heavy cars")
  expect_identical(n$comment[n$name == "File Writer"], "export")

  plot_id <- n$id[n$name == "Plot (base R)"]
  expect_identical(g$outputs[[plot_id]][[1]]$kind, "plot")
  file_out <- g$outputs[[n$id[n$name == "File Writer"]]][[1]]
  expect_identical(file_out$path, "heavy.csv")
  expect_true(isTRUE(file_out$planned))
  expect_false(file.exists("heavy.csv"))
})

test_that("assigned objects connect statements", {
  g <- tn_graph(text = "a <- mtcars |> subset(cyl == 4)\nb <- a |> head(2)")
  expect_identical(g$edges$from[g$edges$to == "n3"], "n2")
})

test_that("executed scripts capture console output under their comment", {
  code <- paste(
    "efficient <- mtcars |> subset(mpg > 25)",
    "#@ Summary of efficient cars",
    "summary(efficient)",
    sep = "\n")
  g <- tn_graph(text = code, execute = TRUE, echo = FALSE)
  n <- g$nodes
  expect_true(all(n$status == "g"))
  cons <- n$id[n$name == "Console"]
  expect_identical(n$comment[n$id == cons], "Summary of efficient cars")
  expect_identical(g$outputs[[cons]][[1]]$kind, "console")
  expect_identical(g$edges$from[g$edges$to == cons], "n2")
})

test_that("echo prints outputs with their comment", {
  code <- "#@ Fuel economy\nsummary(mtcars$mpg)"
  expect_output(tn_graph(text = code, execute = TRUE, echo = TRUE), "Fuel economy")
})

test_that("exactly one of file or text is required", {
  expect_error(tn_graph())
  expect_error(tn_graph(file = "a.R", text = "x"))
})
