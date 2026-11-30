test_that("static pipelines are parsed without running anything", {
  g <- tn_pipe(not_existing_data |> filter(x > 1) |> left_join(lookup, by = "id"))
  expect_s3_class(g, "tn_graph")
  expect_false(g$executed)
  expect_identical(g$nodes$name,
                   c("not_existing_data", "Row Filter", "lookup", "Joiner (left)"))
  expect_true(all(g$nodes$status == "y"))
  expect_identical(nrow(g$edges), 3L)
})

test_that("executed pipelines record status and dimensions", {
  g <- tn_pipe(mtcars |> subset(mpg > 25) |> head(3), execute = TRUE)
  expect_true(g$executed)
  expect_true(all(g$nodes$status == "g"))
  expect_identical(g$nodes$dims, c("32 \u00d7 11", "6 \u00d7 11", "3 \u00d7 11"))
})

test_that("errors turn a node red and stop downstream steps", {
  g <- tn_pipe(mtcars |> subset(no_such_column > 1) |> head(3), execute = TRUE)
  expect_identical(g$nodes$status, c("g", "r", "y"))
  expect_match(g$nodes$message[2], "no_such_column")
})

test_that("files written while executing are captured", {
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp))
  g <- tn_pipe(write.csv(mtcars, tmp), execute = TRUE)
  id <- g$nodes$id[g$nodes$name == "File Writer"]
  out <- g$outputs[[id]][[1]]
  expect_identical(out$kind, "file")
  expect_identical(normalizePath(out$path), normalizePath(tmp))
  expect_true(length(out$text) > 0)
})

test_that("console output is captured", {
  g <- tn_pipe(print(head(mtcars, 2)), execute = TRUE)
  id <- g$nodes$id[g$nodes$name == "Console"]
  expect_identical(g$outputs[[id]][[1]]$kind, "console")
})

test_that("tn_register changes how a function is drawn", {
  tn_register("clean_names", "Column Renamer", category = "manip", icon = "columns")
  g <- tn_pipe(raw |> clean_names())
  expect_identical(g$nodes$name[2], "Column Renamer")
  expect_error(tn_register("x", "X", category = "nope"))
})
