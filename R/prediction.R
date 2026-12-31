# Hold out whole sampling areas so each person and their neighbors stay in one fold.
prediction <- function(x, y, trait, key, folds) {
  score <- (ratings(x, trait)$gap + 6) / 12
  ok <- complete.cases(score, y[[key]])
  if (startsWith(key, "thermo")) ok <- ok & complete.cases(y[1:2])
  d <- data.frame(y = as.numeric(y[[key]][ok]), wt = x$v080102a[ok], fold = folds[ok])
  binary <- key %in% c("vote_pre", "vote_post", "hope", "ready", "jobs", "hiring")
  loss <- function(predictor) {
    d$score <- predictor
    predictions <- rep(NA_real_, nrow(d))
    for (i in unique(d$fold)) {
      train <- d[d$fold != i, ]
      fit <- glm(y ~ score,
        data = train, weights = train$wt / mean(train$wt),
        family = if (binary) quasibinomial() else gaussian()
      )
      stopifnot(fit$converged)
      predictions[d$fold == i] <- predict(fit, d[d$fold == i, ], type = "response")
    }
    weighted.mean((d$y - predictions)^2, d$wt)
  }
  oral <- loss(score[ok, 2])
  acasi <- loss(score[ok, 1])
  data.frame(trait, outcome = key, n = nrow(d), oral, acasi, difference = oral - acasi)
}
