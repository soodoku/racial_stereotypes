# Pre minus post in both surveys. Separate panels contribute independent sampling error.
compare_panels <- function(anes, naes) {
  keys <- c("trait", "item")
  stopifnot(!anyDuplicated(anes[keys]), !anyDuplicated(naes[keys]))
  z <- merge(anes, naes[c(keys, "difference", "se", "n")], by = keys, suffixes = c("", "_naes"))
  stopifnot(nrow(z) == nrow(anes), all(is.finite(z$se_naes)), all(z$n > 1))
  estimate <- z$delta - z$difference
  v1 <- z$se^2
  v2 <- z$se_naes^2
  se <- sqrt(v1 + v2)
  df <- (v1 + v2)^2 / (v1^2 / z$df + v2^2 / (z$n - 1))
  half <- qt(.975, df) * se
  data.frame(z[keys],
    anes = z$delta, naes = z$difference, estimate, se, df,
    lower = estimate - half, upper = estimate + half,
    p = 2 * pt(-abs(estimate / se), df)
  )
}
