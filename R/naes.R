naes_sample <- function(x, weights) {
  stopifnot(!anyNA(x$RKEY), !anyNA(weights$RKEY), !anyDuplicated(x$RKEY), !anyDuplicated(weights$RKEY))
  white <- function(z) {
    tolower(trimws(as.character(haven::as_factor(z)))) %in% c("respondent is white male", "respondent is white female")
  }
  x <- x[white(x$SE01_4) & white(x$SE01_5), ]
  idx <- match(x$RKEY, weights$RKEY)
  if (anyNA(idx)) stop("Missing weights for eligible respondents")
  x$wt <- as.numeric(weights$WT_45[idx])
  stopifnot(all(is.finite(x$wt)), all(x$wt > 0))
  x
}

naes_score <- function(z) {
  label <- tolower(trimws(as.character(haven::as_factor(z))))
  label[label %in% c("extremely hardworking", "extremely intelligent")] <- "0"
  label[label %in% c("extremely lazy", "extremely unintelligent")] <- "100"
  label[label %in% c("skipped", "(other)")] <- NA
  if (!all(is.na(label) | label %in% as.character(0:100))) stop("Unexpected NAES rating")
  as.numeric(label)
}

naes_table <- function(x) {
  gap <- function(i, wave) {
    field <- function(j) naes_score(x[[sprintf("SB%02d_%d", j, wave)]])
    sign(field(i + 3) - field(i))
  }
  g <- cbind(gap(1, 4), gap(1, 5), gap(2, 4), gap(2, 5))
  ok <- complete.cases(g)
  d <- data.frame(id = x$RKEY[ok], wt = x$wt[ok])
  bind(lapply(1:2, function(i) {
    bind(lapply(1:-1, function(k) {
      pre <- 100 * (g[, 2 * i - 1] == k)
      post <- 100 * (g[, 2 * i] == k)
      result <- contrast(pre[ok], post[ok], d)
      names(result)[2:3] <- c("wave5", "wave4")
      data.frame(
        trait = c("work", "intelligence")[i], item = c("lower", "equal", "higher")[k + 2],
        eligible = nrow(x), n4 = sum(!is.na(pre)), n5 = sum(!is.na(post)),
        available4 = weighted.mean(pre, x$wt, na.rm = TRUE),
        available5 = weighted.mean(post, x$wt, na.rm = TRUE), result
      )
    }))
  }))
}
