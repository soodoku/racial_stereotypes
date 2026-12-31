bind <- function(xs) do.call(rbind, unname(xs))

design <- function(d, area = FALSE) {
  if (area) {
    survey::svydesign(~area_id, strata = ~stratum, weights = ~wt, data = d, nest = TRUE)
  } else {
    survey::svydesign(~id, weights = ~wt, data = d)
  }
}

base_data <- function(x) {
  data.frame(id = x$v080001, wt = x$v080102a, area_id = x$v081205, stratum = x$v081206)
}

contrast <- function(pre, post, d) {
  d$change <- pre - post
  fit <- survey::svymean(~change, design(d))
  se <- as.numeric(survey::SE(fit))
  delta <- as.numeric(coef(fit))
  df <- nrow(d) - 1
  data.frame(
    n = nrow(d), oral = weighted.mean(post, d$wt), acasi = weighted.mean(pre, d$wt),
    difference = delta, se, lower = delta - qt(.975, df) * se, upper = delta + qt(.975, df) * se,
    p = 2 * pt(-abs(delta / se), df), unweighted = mean(d$change)
  )
}

descriptives <- function(x, trait) {
  z <- ratings(x, trait)
  ok <- complete.cases(z$gap)
  d <- base_data(x)[ok, ]
  compare <- function(tab, item, a, b) {
    data.frame(table = tab, trait, item, contrast(a, b, d))
  }
  means <- lapply(names(z), function(key) {
    pair <- z[[key]][ok, ]
    score <- if (key == "gap") (pair + 6) / 12 else pair / 6
    compare(2, key, score[, 1], score[, 2])
  })
  shares <- lapply(1:-1, function(k) {
    pair <- 100 * (sign(z$gap[ok, ]) == k)
    compare(3, c("lower", "equal", "higher")[k + 2], pair[, 1], pair[, 2])
  })
  moves <- lapply(names(z), function(key) {
    pair <- z[[key]][ok, ]
    change <- pair[, 1] - pair[, 2]
    compare(4, key, 100 * (change > 0), 100 * (change < 0))
  })
  bind(c(means, shares, moves))
}

slopes <- function(x, y, trait, key, area = FALSE) {
  gap <- (ratings(x, trait)$gap + 6) / 12
  ok <- complete.cases(gap, y[[key]])
  if (startsWith(key, "thermo")) ok <- ok & complete.cases(y[1:2])
  d <- base_data(x)
  d$response <- as.numeric(y[[key]])
  d$eligible <- ok
  # A separate intercept and slope per mode reproduce two regressions.
  # Keeping the same respondent ID in both rows retains their covariance.
  stacked <- rbind(
    transform(d, oral = 1, score = gap[, 2]),
    transform(d, oral = 0, score = gap[, 1])
  )
  if (area) {
    frame <- attr(x, "frame")
    extra <- frame[!frame$id %in% d$id, ]
    stacked <- rbind(stacked, transform(extra, response = NA, eligible = FALSE, oral = 0, score = NA))
  }
  stacked$acasi <- 1 - stacked$oral
  binary <- key %in% c("vote_pre", "vote_post", "hope", "ready", "jobs", "hiring")
  des <- if (area) subset(design(stacked, TRUE), eligible) else design(stacked[stacked$eligible, ])
  fit <- survey::svyglm(response ~ 0 + oral + acasi + oral:score + acasi:score,
    design = des, family = if (binary) quasibinomial() else gaussian()
  )
  stopifnot(fit$converged)
  b <- unname(coef(fit)[3:4])
  v <- vcov(fit)[3:4, 3:4]
  delta <- b[1] - b[2]
  se <- sqrt(sum(diag(v)) - 2 * v[1, 2])
  df <- survey::degf(des) - 1
  data.frame(trait,
    outcome = key, n = sum(ok), oral = b[1], oral_se = sqrt(v[1, 1]),
    acasi = b[2], acasi_se = sqrt(v[2, 2]), difference = delta,
    independent_p = 2 * pnorm(-abs(delta / sqrt(sum(diag(v))))),
    paired_se = se, lower = delta - qt(.975, df) * se, upper = delta + qt(.975, df) * se,
    paired_p = 2 * pt(-abs(delta / se), df)
  )
}

supplement <- function(x, y) {
  d <- base_data(x)
  days <- x$v082003a + x$v084003a
  changes <- list()
  for (trait in c("work", "intelligence")) {
    z <- ratings(x, trait)
    for (key in c("white", "black")) {
      changes[[paste(trait, key, sep = "_")]] <- abs(z[[key]][, 1] - z[[key]][, 2]) / 6
    }
  }
  fields <- c(as.list(y), list(days = days), changes, setNames(lapply(changes, sqrt), paste0("sqrt_", names(changes))))
  stats <- bind(lapply(names(fields), function(key) {
    v <- as.numeric(fields[[key]])
    ok <- !is.na(v)
    z <- v[ok] - mean(v[ok])
    w <- d$wt[ok]
    data.frame(
      item = key, n = sum(ok), mean = weighted.mean(v[ok], w),
      unweighted_mean = mean(v[ok]), unweighted_sd = sd(v[ok]),
      sd = sqrt(as.numeric(survey::svyvar(~value, design(transform(d[ok, ], value = v[ok]))))),
      min = min(v[ok]), max = max(v[ok]), skew = mean(z^3) / mean(z^2)^1.5,
      kurtosis = mean(z^4) / mean(z^2)^2
    )
  }))
  estimates <- bind(lapply(names(changes), function(key) {
    dat <- na.omit(transform(d, days = days, change = sqrt(changes[[key]])))
    fit <- survey::svyglm(change ~ days, design(dat))
    data.frame(
      item = key, n = nrow(dat), slope = unname(coef(fit)[2]),
      se = sqrt(vcov(fit)[2, 2]), r2 = 1 - deviance(fit) / fit$null.deviance
    )
  }))
  list(stats = stats, timing = estimates)
}

area_shares <- function(x, trait, item = "higher") {
  g <- ratings(x, trait)$gap
  frame <- attr(x, "frame")
  d <- base_data(x)
  category <- switch(item, higher = 1, equal = 0, lower = -1, stop("Unknown comparison"))
  d$change <- 100 * ((sign(g[, 1]) == category) - (sign(g[, 2]) == category))
  frame$change <- d$change[match(frame$id, d$id)]
  fit <- survey::svymean(~change, design(frame, TRUE), na.rm = TRUE)
  se <- as.numeric(survey::SE(fit))
  delta <- as.numeric(coef(fit))
  df <- survey::degf(design(frame, TRUE))
  data.frame(trait, delta, se, df,
    lower = delta - qt(.975, df) * se,
    upper = delta + qt(.975, df) * se, p = 2 * pt(-abs(delta / se), df)
  )
}

sensitivity <- function(x, trait) {
  gap <- ratings(x, trait)$gap
  delta <- 100 * ((gap[, 1] > 0) - (gap[, 2] > 0))
  estimate <- function(use) weighted.mean(delta[use], x$v080102a[use], na.rm = TRUE)
  dropped <- vapply(unique(x$v081205), function(i) estimate(x$v081205 != i), numeric(1))
  data.frame(trait,
    areas = length(dropped), single_race = estimate(x$v083251b == -1),
    minimum = min(dropped), maximum = max(dropped)
  )
}
