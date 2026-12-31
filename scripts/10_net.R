source("R/data.R")
source("R/analysis.R")
x <- panel()
reference <- read.csv("tabs/table3.csv")
online <- read.csv("tabs/table7.csv")
traits <- c("work", "intelligence")

estimate_net <- function(trait_name) {
  gap <- ratings(x, trait_name)$gap
  score <- 100 * sign(gap)
  frame <- attr(x, "frame")
  summarize <- function(values, measure) {
    change <- values[, 1] - values[, 2]
    frame$change <- change[match(frame$id, x$v080001)]
    des <- design(frame, TRUE)
    fit <- survey::svymean(~change, des, na.rm = TRUE)
    data.frame(
      trait = trait_name, measure, difference = as.numeric(coef(fit)),
      se = as.numeric(survey::SE(fit)), df = survey::degf(des)
    )
  }
  net <- summarize(score, "anes_net")
  magnitude <- summarize(gap, "anes_mean_gap")
  unequal <- summarize(abs(score), "anes_unequal")
  check <- function(d) d$difference[d$item == "higher"] - d$difference[d$item == "lower"]
  stopifnot(abs(net$difference - check(subset(reference, trait == trait_name))) < 1e-7)
  a <- subset(online, trait == trait_name)
  stopifnot(setequal(a$item, c("higher", "equal", "lower")), length(unique(a$n)) == 1, nrow(a) == 3)
  # The three changes sum to zero. Var(H-L) = 2 Var(H) + 2 Var(L) - Var(equal).
  v <- sum(ifelse(a$item == "equal", -1, 2) * a$se^2)
  naes <- data.frame(trait = trait_name, measure = "naes_net", difference = check(a), se = sqrt(v), df = a$n[1] - 1)
  total <- net$se^2 + v
  residual <- data.frame(
    trait = trait_name, measure = "anes_minus_naes_net", difference = net$difference - naes$difference,
    se = sqrt(total), df = total^2 / (net$se^4 / net$df + v^2 / naes$df)
  )
  rbind(net, magnitude, unequal, naes, residual)
}
results <- bind(lapply(traits, estimate_net))
margin <- qt(.975, results$df) * results$se
results$lower <- results$difference - margin
results$upper <- results$difference + margin
write.csv(results, "tabs/net.csv", row.names = FALSE)
print(results)

transitions <- bind(lapply(traits, function(key) {
  g <- sign(ratings(x, key)$gap)
  ok <- complete.cases(g)
  wt <- x$v080102a[ok]
  labels <- c("Black higher", "Equal", "White higher")
  cells <- expand.grid(acasi = labels, oral = labels, stringsAsFactors = FALSE)
  cells$trait <- key
  cells$n <- cells$percent <- 0
  for (i in seq_len(nrow(cells))) {
    hit <- labels[g[ok, 1] + 2] == cells$acasi[i] & labels[g[ok, 2] + 2] == cells$oral[i]
    cells$n[i] <- sum(hit)
    cells$percent[i] <- 100 * weighted.mean(hit, wt)
  }
  cells
}))
write.csv(transitions, "tabs/transitions.csv", row.names = FALSE)

# A difference of two seven-point ratings ranges from -6 to +6.
sizes <- bind(lapply(traits, function(key) {
  z <- ratings(x, key)
  ok <- complete.cases(z$gap)
  wt <- x$v080102a[ok]
  avg <- function(v) weighted.mean(v[ok], wt)
  oral <- z$gap[, 2]
  private <- z$gap[, 1]
  spread <- sqrt(avg((oral - avg(oral))^2))
  row <- subset(results, trait == key & measure == "anes_mean_gap")
  data.frame(
    trait = key, oral = avg(oral), private = avg(private), change = row$difference,
    white_change = avg(z$white[, 1] - z$white[, 2]), black_change = avg(z$black[, 1] - z$black[, 2]),
    normalized = row$difference / 12, lower = row$lower / 12, upper = row$upper / 12,
    oral_sd = spread, change_in_oral_sd = row$difference / spread,
    private_equal = 100 * avg(private == 0), white_among_unequal = 100 * avg(private > 0) / avg(private != 0)
  )
}))
write.csv(sizes, "tabs/gap_size.csv", row.names = FALSE)

# Keep the direction of each gap so opposing rankings cannot hide large distances.
distances <- bind(lapply(traits, function(key) {
  gap <- ratings(x, key)$gap
  ok <- complete.cases(gap)
  wt <- x$v080102a[ok]
  bind(lapply(1:2, function(i) {
    v <- gap[ok, i]
    stopifnot(all(v %in% -6:6))
    bins <- -6:6
    data.frame(
      trait = key, interview = c("private", "oral")[i], steps = bins,
      n = vapply(bins, function(k) sum(v == k), integer(1)),
      percent = vapply(bins, function(k) 100 * weighted.mean(v == k, wt), numeric(1))
    )
  }))
}))
write.csv(distances, "tabs/gap_distribution.csv", row.names = FALSE)

# Repeated ties address whether equality appears only when speaking to an interviewer.
equality <- bind(lapply(traits, function(key) {
  g <- ratings(x, key)$gap
  ok <- complete.cases(g)
  d <- attr(x, "frame")
  idx <- match(d$id, x$v080001[ok])
  d$private <- 100 * (g[ok, 1][idx] == 0)
  d$oral <- 100 * (g[ok, 2][idx] == 0)
  d$both <- 100 * (d$private == 100 & d$oral == 100)
  d$within_one <- 100 * (abs(g[ok, 1][idx]) <= 1)
  d$large_change <- 100 * ((abs(g[ok, 1][idx]) >= 3) - (abs(g[ok, 2][idx]) >= 3))
  des <- design(d, TRUE)
  fit <- survey::svymean(~private + oral + both + within_one + large_change, des, na.rm = TRUE)
  margin <- qt(.975, survey::degf(des)) * as.numeric(survey::SE(fit))
  avg <- as.numeric(coef(fit))
  data.frame(trait = key, measure = names(coef(fit)), percent = avg, lower = avg - margin, upper = avg + margin)
}))
write.csv(equality, "tabs/equality.csv", row.names = FALSE)
