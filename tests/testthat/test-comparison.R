source("../../R/comparison.R")

test_that("differences preserve the direction of time and exhaust all categories", {
  x <- read.csv("../../tabs/panel_comparison.csv")
  expect_equal(nrow(x), 6L)
  expect_equal(as.numeric(tapply(x$estimate, x$trait, sum)), c(0, 0))
  a <- read.csv("../../tabs/area_shares.csv")
  b <- read.csv("../../tabs/table7.csv")
  for (key in a$trait) {
    row <- subset(x, trait == key & item == "higher")
    anes <- subset(a, trait == key)
    naes <- subset(b, trait == key & item == "higher")
    expect_equal(row$estimate, anes$delta - (naes$wave4 - naes$wave5))
    expect_equal(row$se^2, anes$se^2 + naes$se^2)
    expect_true(row$lower < 0 && row$upper > 0)
  }
  expect_equal(sum(x$holm_p < .05), 3)
})

test_that("panels match on labels and a missing or duplicate comparison fails", {
  a <- data.frame(trait = c("work", "intelligence"), item = "higher", delta = 4, se = 3, df = 50)
  b <- data.frame(trait = rev(a$trait), item = "higher", difference = c(5, 1), se = 4, n = 51)
  x <- compare_panels(a, b)
  expect_equal(x$estimate[x$trait == "work"], 3)
  expect_equal(x$se, c(5, 5))
  expect_error(compare_panels(a, b[1, ]))
  expect_error(compare_panels(a, rbind(b, b)))
})
