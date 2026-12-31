tab <- function(name) read.csv(paste0("../../tabs/", name, ".csv"))
source("../../R/data.R")
source("../../R/analysis.R")
source("../../R/naes.R")

test_that("historical samples and both scale directions match Table 1", {
  a <- tab("table1")
  expect_equal(a$n, c(996, 981, 575, 570, 525, 523, 747, 746))
  expect_equal(round(a$percent, 2), c(59.08, 52.04, 51.59, 44.39, 59.19, 49.23, 50.03, 40.27))
})

test_that("paired tables conserve respondents, directions and totals", {
  expect_equal(tab("flow")$n, c(2322, 1198, 1136, 1040, 1018, 1009))
  a <- tab("table2")
  expect_equal(a$n, rep(c(991, 994), each = 3))
  expect_equal(a$oral, c(.527, .662, .567, .568, .685, .559), tolerance = .001, scale = 1)
  expect_lt(max(abs(a$acasi - c(.490, .638, .574, .546, .689, .571))), .0006)
  b <- tab("table3")
  expect_equal(round(b$oral, 2), c(44.97, 51.82, 3.21, 39.74, 58.51, 1.75))
  expect_equal(round(b$acasi, 2), c(49.34, 42.20, 8.46, 43.96, 52.66, 3.38))
  expect_equal(as.numeric(tapply(b$difference, b$trait, sum)), c(0, 0))
  expect_equal(round(b$p[c(1, 4)], 3), c(.018, .018))
  m <- tab("table4")
  expect_equal(round(m$oral, 2), c(37.01, 33.74, 24.97, 34.04, 27.34, 19.62))
  expect_equal(round(m$acasi, 2), c(22.37, 24.20, 30.58, 24.51, 28.16, 27.71))
  expect_equal(round(m$difference[5], 3), .812)
  expect_equal(round(tab("area_shares")$se, 3), c(2.200, 1.966))
})

test_that("48 slopes and all model denominators match the manuscript", {
  d <- tab("tables5_6")
  expect_equal(d$n, c(
    970, 970, 720, 764, 990, 853, 945, 860, 520, 928, 917, 979,
    972, 972, 720, 764, 993, 854, 946, 861, 522, 930, 922, 983
  ))
  oral <- -c(
    .37, .41, 4.38, 3.52, .77, 5.90, 5.97, .59, 8.32, 3.09, .50, .57,
    .40, .43, 3.87, 3.59, .91, 7.90, 6.34, .56, 8.10, 2.65, .59, .66
  )
  acasi <- -c(
    .28, .26, 3.12, 2.76, .47, 3.78, 3.27, .40, 4.04, 1.46, .32, .47,
    .26, .20, 3.02, 2.79, .59, 4.64, 3.97, .44, 5.13, 2.33, .37, .55
  )
  expect_lt(max(abs(d$oral - oral)), .0051)
  expect_lt(max(abs(d$acasi - acasi)), .0051)
  expect_equal(tab("presidential_voters")$n, c(717, 717))
  expect_equal(sum(d$paired_p < .05), 12)
  expect_equal(sum(d$holm_p < .05), 6)
  expect_equal(tab("prediction")$n, d$n)
})

test_that("a direct weighted regression and respondent influence agree with the joint fit", {
  x <- haven::read_dta("../../data/raw/2008.dta") |> haven::zap_labels()
  names(x) <- tolower(names(x))
  d <- subset(x, v083251a %in% c(50, 85) & v083256 == 5 & v081001 == 1 &
                v083207a > 0 & v083207b > 0 & v085174a > 0 & v085174b > 0)
  response <- outcomes(d)$feelings
  use <- is.finite(response)
  w <- d$v080102a[use]
  influence <- function(gap) {
    z <- gap[use] / 12
    z <- z - weighted.mean(z, w)
    fit <- lm(response[use] ~ z, weights = w)
    w * z * residuals(fit) / sum(w * z^2)
  }
  u <- influence(d$v085174b - d$v085174a) - influence(d$v083207b - d$v083207a)
  expect_equal(length(u), 990)
  expect_equal(sd(u) * sqrt(length(u)), tab("tables5_6")$paired_se[5])
})

test_that("supplement counts, day gap and timing regressions reproduce", {
  s <- tab("tablesA1_A2")
  expect_equal(s$n[1:13], c(994, 999, 726, 775, 1007, 865, 958, 873, 529, 944, 935, 994, 1009))
  expect_equal(round(s$mean[13], 2), 54.78)
  expect_equal(round(s$unweighted_mean[13], 2), 53.84)
  expect_equal(round(s$unweighted_sd[13], 2), 19.96)
  expect_equal(round(tab("tableA3")$slope, 4), c(.0002, .0003, -.0001, -.0002))
  expect_equal(round(tab("tableA3")$se, 4), rep(.0005, 4))
})

test_that("NAES respects labels, keys, wave-specific missingness and reversed scales", {
  a <- haven::labelled(c(0, 1, 100, 999), c("Extremely hardworking" = 0, "Extremely lazy" = 100, Skipped = 999))
  expect_equal(naes_score(a), c(0, 1, 100, NA))
  x <- data.frame(RKEY = 1:6, SE01_4 = "Respondent is white male", SE01_5 = "Respondent is white female")
  for (wave in 4:5) {
    for (j in c(1, 2, 4, 5)) x[[sprintf("SB%02d_%d", j, wave)]] <- c(50, 20, 50, 80, 0, 10)
  }
  x$SB04_4 <- c(60, 0, 50, 90, 10, NA)
  w <- data.frame(RKEY = 6:1, WT_45 = 6:1)
  expect_error(naes_sample(x, rbind(w, w[1, ])))
  expect_error(naes_sample(x, w[-1, ]))
  d <- naes_sample(x, w)
  expect_equal(d$wt, 1:6)
  result <- naes_table(d)
  expect_equal(result$n, rep(5, 6))
  expect_equal(result$n5[1], 6)
  expect_equal(result$wave4[1], 100 * 10 / 15)
})

test_that("headline estimates are stable across area omissions", {
  d <- tab("sensitivity")
  expect_equal(d$areas, c(82, 82))
  expect_equal(round(d$minimum, 2), c(3.64, 3.37))
  expect_equal(round(d$maximum, 2), c(5.34, 4.97))
  expect_equal(round(d$single_race, 2), c(4.46, 4.10))
  expect_equal(sum(tab("prediction")$difference < 0), 23)
  expect_equal(tab("nonresponse")$all_refused, 27)
})
