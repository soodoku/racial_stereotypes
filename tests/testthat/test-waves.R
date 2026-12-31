source("../../R/analysis.R")
source("../../R/naes.R")
source("../../R/waves.R")

test_that("rounding creates ties but never reverses a ranking", {
  expect_equal(seven(c(0, 8, 9, 50, 91, 92, 100)), c(0, 0, 1, 3, 5, 6, 6))
  expect_true(all(diff(seven(0:100)) >= 0))
  x <- data.frame(SB01_4 = c(0, 55, 99), SB04_4 = c(7, 55, 1))
  expect_equal(ranking(x, "work", 4), c(1, 0, -1))
  expect_equal(ranking(x, "work", 4, seven), c(0, 0, -1))
})

test_that("weighted changes retain person pairing and ignore weight units", {
  z <- c(100, -100, 0)
  expect_equal(change_stats(z, c(2, 1, 1))$change, 25)
  expect_equal(change_stats(z, 1:3), change_stats(z, 10 * 1:3))
  expect_error(change_stats(z, 0:2))
})
