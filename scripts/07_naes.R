source("R/analysis.R")
source("R/naes.R")
cols <- c("RKEY", "SE01_4", "SE01_5", paste0("SB0", rep(c(1, 2, 4, 5), 2), "_", rep(4:5, each = 4)))
files <- file.path("data/raw", paste0("naes08_online_", c("all_waves_data_compact", "weights"), ".dta"))
if (all(file.exists(files))) {
  responses <- haven::read_dta(files[1], col_select = tidyselect::all_of(tolower(cols)))
  weights <- haven::read_dta(files[2], col_select = c("rkey", "wt_45"))
  names(responses) <- toupper(names(responses))
  names(weights) <- toupper(names(weights))
} else {
  files <- file.path("data/raw", paste0("naes08-online-", c("all-waves-data-full", "weights"), ".sav"))
  if (!all(file.exists(files))) stop("Supply the compact Stata pair or full SPSS pair listed in data/README.md")
  responses <- haven::read_sav(files[1], col_select = tidyselect::all_of(cols))
  weights <- haven::read_sav(files[2], col_select = c("RKEY", "WT_45"))
}
stopifnot(nrow(responses) == 28985, setequal(responses$RKEY, weights$RKEY))
result <- naes_table(naes_sample(responses, weights))
# Verify the published margins separately from the test of change.
stopifnot(
  all(result$eligible == 13115), all(result$n == 12871),
  all(result$n4 == result$n), all(result$n5 == result$n),
  all(round(result$wave4, 2) == c(50.61, 29.30, 20.09, 46.88, 31.92, 21.20)),
  all(round(result$wave5, 2) == c(47.17, 30.92, 21.91, 45.05, 32.41, 22.55))
)

# Independent check using numeric codes and the weighted variance of person-level changes.
sample_data <- naes_sample(responses, weights)
raw <- as.matrix(sample_data[cols[-(1:3)]])
valid <- rowSums(is.na(raw) | raw == 999) == 0
stopifnot(sum(valid) == 12871)
w <- sample_data$wt[valid]
for (i in 1:2) {
  pre <- sign(raw[valid, i + 2] - raw[valid, i])
  post <- sign(raw[valid, i + 6] - raw[valid, i + 4])
  net <- 100 * (pre - post)
  rows <- result[result$trait == c("work", "intelligence")[i], ]
  variance <- sum(ifelse(rows$item == "equal", -1, 2) * rows$se^2)
  stopifnot(
    abs(weighted.mean(net, w) - (rows$difference[1] - rows$difference[3])) < 1e-8,
    abs(sd(w * (net - weighted.mean(net, w))) / mean(w) / sqrt(length(w)) - sqrt(variance)) < 1e-8
  )
  for (k in 1:-1) {
    change <- 100 * ((pre == k) - (post == k))
    delta <- sum(w * change) / sum(w)
    se <- sd(w * (change - delta)) / sqrt(length(w)) / mean(w)
    row <- (i - 1) * 3 + 2 - k
    stopifnot(abs(result$difference[row] - delta) < 1e-8, abs(result$se[row] - se) < 1e-8)
  }
}

print(result)
dir.create("tabs", showWarnings = FALSE)
write.csv(result, "tabs/table7.csv", row.names = FALSE)
