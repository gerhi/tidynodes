test_that("magrittr pipes are rewritten like native pipes", {
  e <- tidynodes:::.unpipe(quote(x %>% f(a) %>% g(b = 1)))
  expect_identical(e, quote(g(f(x, a), b = 1)))
})

test_that("the magrittr dot placeholder is respected", {
  e <- tidynodes:::.unpipe(quote(x %>% f(a, .)))
  expect_identical(e, quote(f(a, x)))
})

test_that("function names are found with and without namespace", {
  expect_identical(tidynodes:::.fun_name(quote(dplyr::filter(x))), "filter")
  expect_identical(tidynodes:::.fun_name(quote(filter(x))), "filter")
})

test_that("data arguments: named ones first, then positional", {
  da <- tidynodes:::.data_args
  expect_identical(da(quote(mutate(df, x = y)), 1, ".data"), 1L)
  expect_identical(da(quote(left_join(a, b, by = "k")), 2, c("x", "y")), c(1L, 2L))
  expect_identical(da(quote(lm(y ~ x, data = d)), 1, "data"), 2L)
  expect_length(da(quote(read_csv("x.csv")), 0, character(0)), 0)
})
