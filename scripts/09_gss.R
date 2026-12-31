source("R/gss.R")
results <- rbind(gss_year(2022), gss_year(2024))
primary <- subset(results, trait == "work" & outcome %in% c("equal", "net", "mean_gap"))
average <- do.call(rbind, lapply(split(primary, primary$outcome), function(rows) {
  stopifnot(identical(rows$year, c(2022, 2024)))
  delta <- mean(rows$difference)
  se <- sqrt(sum(rows$se^2)) / 2
  data.frame(outcome = rows$outcome[1], difference = delta, se, lower = delta - 1.96 * se, upper = delta + 1.96 * se)
}))
dir.create("tabs", showWarnings = FALSE)
write.csv(results, "tabs/gss.csv", row.names = FALSE)
write.csv(average, "tabs/gss_average.csv", row.names = FALSE)
print(average)

ties <- subset(primary, outcome == "equal")
spread <- diff(ties$difference)
se <- sqrt(sum(ties$se^2))
comparison <- data.frame(
  difference = spread, se, lower = spread - 1.96 * se, upper = spread + 1.96 * se,
  p = 2 * pnorm(-abs(spread / se))
)
write.csv(comparison, "tabs/gss_years.csv", row.names = FALSE)
print(comparison)

# Calibration only. This assumes the full ANES contrast carries over to web versus all other modes.
anes <- subset(read.csv("tabs/table3.csv"), trait == "work" & item == "equal")
web <- subset(results, trait == "work" & outcome == "web_among_pairs")
stopifnot(identical(web$year, ties$year), nrow(anes) == 1)
benchmark <- data.frame(
  year = ties$year, web_change = web$difference,
  projected = anes$difference * web$difference / 100, observed = ties$difference
)
print(benchmark)
write.csv(benchmark, "tabs/gss_benchmark.csv", row.names = FALSE)
