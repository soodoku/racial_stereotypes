gss_gap <- function(white, black, trait) {
  stopifnot(trait %in% c("work", "intelligence"))
  # A 1 denotes hard-working but unintelligent.
  if (trait == "work") sign(black - white) else sign(white - black)
}

gss_difference <- function(design, outcome, value) {
  design$variables$value <- value
  use <- design[!is.na(value), ]
  x <- use$variables
  fit <- survey::svyglm(value ~ web, design = use)
  means <- sapply(0:1, function(i) {
    k <- x$web == i
    weighted.mean(x$value[k], x$wtssnrps[k])
  })
  delta <- unname(coef(fit)[2])
  stopifnot(abs(delta - diff(means)) < 1e-7)
  se <- sqrt(vcov(fit)[2, 2])
  data.frame(
    outcome, n_person = sum(x$web == 0), n_web = sum(x$web == 1),
    person_first = means[1], web_first = means[2], difference = delta, se,
    lower = delta - 1.96 * se, upper = delta + 1.96 * se,
    unweighted = mean(x$value[x$web == 1]) - mean(x$value[x$web == 0])
  )
}

gss_year <- function(year) {
  columns <- c(
    "modesequence", "ballot", "race", "hispanic", "age", "educ", "sex", "mode",
    "vstrat", "vpsu", "wtssnrps", "workwhts", "workblks"
  )
  if (year == 2022) columns <- c(columns, "intlwhts", "intlblks")
  raw <- haven::read_dta(sprintf("data/raw/gss%d.dta", year), col_select = tidyselect::all_of(columns))
  d <- data.frame(lapply(raw, as.numeric))
  d <- d[d$modesequence %in% 1:2, ]
  expected <- if (year == 2022) c(1540, 2004) else c(1511, 1798)
  stopifnot(all(table(d$modesequence) == expected), all(d$wtssnrps > 0))
  d$web <- d$modesequence - 1
  full <- survey::svydesign(~vpsu, strata = ~vstrat, weights = ~wtssnrps, nest = TRUE, data = d)
  eligible <- d$race %in% 1 & d$hispanic %in% 1 & d$ballot %in% 1:2
  sample <- full[eligible, ]
  x <- sample$variables
  compare <- function(label, value) gss_difference(sample, label, value)
  ratings <- function(trait, white, black) {
    gap <- gss_gap(white, black, trait)
    ties <- 100 * (gap == 0)
    missing <- is.na(gap)
    # Assign all missing pairs to opposite extremes in the two arms.
    rows <- rbind(
      compare("equal", ties),
      compare("white_higher", 100 * (gap > 0)),
      compare("black_higher", 100 * (gap < 0)),
      compare("net", 100 * gap),
      compare("mean_gap", if (trait == "work") black - white else white - black),
      compare("missing", 100 * missing),
      compare("web_among_pairs", ifelse(missing, NA, 100 * (x$mode == 4))),
      compare("minimum_equal", ifelse(missing, 100 * (1 - x$web), ties)),
      compare("maximum_equal", ifelse(missing, 100 * x$web, ties))
    )
    stopifnot(abs(sum(rows$difference[1:3])) < 1e-7)
    data.frame(trait, rows)
  }
  out <- rbind(
    data.frame(trait = "sample", rbind(
      compare("completed_web", 100 * (x$mode == 4)),
      compare("age", x$age), compare("education", x$educ), compare("female", 100 * (x$sex == 2))
    )),
    ratings("work", x$workwhts, x$workblks)
  )
  if (year == 2022) out <- rbind(out, ratings("intelligence", x$intlwhts, x$intlblks))
  data.frame(year, out)
}
