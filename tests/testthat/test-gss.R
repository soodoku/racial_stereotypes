source("../../R/gss.R")
test_that("opposite GSS scale directions preserve ties and missing ratings", {
  white <- c(1, 4, 7, NA)
  black <- rep(4, 4)
  expect_equal(gss_gap(white, black, "work"), c(1, 0, -1, NA))
  expect_equal(gss_gap(white, black, "intelligence"), c(-1, 0, 1, NA))
})

test_that("a symmetric loss of ties leaves net preference unchanged", {
  x <- data.frame(web = rep(0:1, each = 4), wtssnrps = 1)
  sample <- survey::svydesign(~1, weights = ~wtssnrps, data = x)
  gap <- c(0, 0, 1, -1, 1, -1, 1, -1)
  expect_equal(gss_difference(sample, "net", 100 * gap)$difference, 0)
  expect_equal(gss_difference(sample, "equal", 100 * (gap == 0))$difference, -50)
})
