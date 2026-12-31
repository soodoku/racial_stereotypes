# Re-express the 101 positions on the nearest of seven evenly spaced anchors.
# The possible half steps (e.g. 100/12) never fall at an integer response.
seven <- function(z) round(6 * z / 100)

ranking <- function(x, trait, wave, scale = identity) {
  j <- if (trait == "work") 1 else 2
  score <- function(i) scale(naes_score(x[[sprintf("SB%02d_%d", i, wave)]]))
  sign(score(j + 3) - score(j))
}

change_stats <- function(z, wt) {
  stopifnot(all(is.finite(z)), all(is.finite(wt)), all(wt > 0), length(z) == length(wt))
  m <- weighted.mean(z, wt)
  se <- sd(wt * (z - m)) / mean(wt) / sqrt(length(z))
  data.frame(n = length(z), change = m, se, lower = m - 1.96 * se, upper = m + 1.96 * se)
}

wave_checks <- function(d, trait) {
  waves <- sapply(3:5, function(i) ranking(d, trait, i))
  coarse <- sapply(4:5, function(i) ranking(d, trait, i, seven))
  keep <- complete.cases(waves[, 2:3])
  triple <- complete.cases(waves) & d$white3
  bind(lapply(1:-1, function(k) {
    z <- 100 * (waves == k)
    short <- 100 * (coarse == k)
    earlier <- z[, 1] - z[, 2]
    later <- z[, 2] - z[, 3]
    binned <- short[, 1] - short[, 2]
    record <- function(contrast, values, three = FALSE) {
      use <- if (three) triple else keep
      wt <- if (three) d$wt345 else d$wt
      data.frame(trait,
        item = c("lower", "equal", "higher")[k + 2], contrast,
        change_stats(values[use], wt[use])
      )
    }
    bind(list(
      record("original", later), record("seven", binned), record("seven_minus_original", binned - later),
      record("spring_to_fall", earlier, TRUE), record("fall_to_winter", later, TRUE),
      record("later_minus_earlier", later - earlier, TRUE)
    ))
  }))
}
