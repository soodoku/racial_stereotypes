anes <- function(year) {
  x <- haven::read_dta(sprintf("data/raw/%d.dta", year))
  names(x) <- tolower(names(x))
  as.data.frame(haven::zap_labels(x))
}

valid <- function(x, codes) replace(x, !x %in% codes, NA_real_)

history_row <- function(year) {
  d <- anes(year)
  sample <- switch(as.character(year),
    "1992" = with(d, v900549 == 1 & !v900676 %in% 1),
    "1996" = with(d, v960067 == 1 & !v960708 %in% 1 & v960922 == 1),
    "2000" = with(d, v001006a == 50 & v000126 == 1),
    "2004" = with(d, v043299a == 50 & is.na(v043299b))
  )
  cols <- switch(as.character(year),
    "1992" = c("v923008", "v926221", "v926222", "v926225", "v926226"),
    "1996" = c("v960003", "v961311", "v961312", "v961314", "v961315"),
    "2000" = c("v000002", "v001574", "v001575", "v001578", "v001579"),
    "2004" = c("v040102", "v045222", "v045223", "v045226", "v045227")
  )
  x <- d[which(sample), cols]
  x[-1] <- lapply(x[-1], valid, 1:7)
  # The 1992 intelligence scale runs from unintelligent to intelligent.
  intel <- sign(x[[4]] - x[[5]]) * if (year == 1992) 1 else -1
  y <- list(work = x[[2]] < x[[3]], intelligence = intel > 0)
  data.frame(year,
    eligible = nrow(x), trait = names(y),
    n = sapply(y, function(z) sum(!is.na(z))),
    percent = 100 * sapply(y, weighted.mean, w = x[[1]], na.rm = TRUE)
  )
}

panel <- function() {
  x <- anes(2008)
  stopifnot(!anyDuplicated(x$v080001))
  white <- x$v083251a %in% c(50, 85)
  eligible <- white & x$v083256 == 5
  both <- eligible & x$v081001 == 1
  ratings <- c(
    "v083207a", "v083207b", "v083208a", "v083208b",
    "v085174a", "v085174b", "v085175a", "v085175b"
  )
  raw <- as.matrix(x[ratings])
  refusal <- apply(raw, 1, function(r) all(r[1:4] == -9) || all(r[5:8] == -9))
  x[ratings] <- lapply(x[ratings], valid, 1:7)
  pre <- both & rowSums(!is.na(x[ratings[1:4]])) > 0
  keep <- pre & rowSums(!is.na(x[ratings[5:8]])) > 0
  flow <- c(
    all = nrow(x), white = sum(white), eligible = sum(eligible),
    both = sum(both), pre = sum(pre), retained = sum(keep)
  )
  stopifnot(all(flow == c(2322, 1198, 1136, 1040, 1018, 1009)))
  write.csv(data.frame(stage = names(flow), n = flow), "tabs/flow.csv", row.names = FALSE)
  excluded <- both & !keep
  write.csv(
    data.frame(
      all_refused = sum(excluded & refusal),
      other_missing = sum(excluded & !refusal)
    ),
    "tabs/nonresponse.csv",
    row.names = FALSE
  )
  frame <- base_data(x[x$v080102a > 0, ])
  x <- x[keep, ]
  attr(x, "frame") <- frame
  stopifnot(all(x$v080102a > 0))
  x
}

amp <- function(x, start) {
  z <- as.matrix(x[paste0("v085", start + 0:23)])
  stopifnot(all(z %in% c(-5, -4, 0, 1)), !any(z[, -1] == -4))
  z[z < 0] <- NA
  ifelse(rowSums(is.na(z)) <= 1, rowMeans(z, na.rm = TRUE), NA_real_)
}

outcomes <- function(x, voters_only = FALSE) {
  yes <- function(z) as.numeric(valid(z, c(1, 5)) == 1)
  thermo <- function(a, b) (100 + valid(a, 0:100) - valid(b, 0:100)) / 200
  scale5 <- function(z) (valid(z, 1:5) - 1) / 4
  avg <- function(a, b) rowMeans(cbind(a, b), na.rm = TRUE)
  # The original logit includes code 5 (did not vote for president).
  voter <- if (voters_only) x$v085044 == 1 else x$v085044 %in% c(1, 5)
  with(x, data.frame(
    thermo_pre = thermo(v083037a, v083037b),
    thermo_post = thermo(v085063b, v085063c),
    vote_pre = ifelse(voter, valid(v083169a, c(1, 2, 5, 7)) == 1, NA),
    vote_post = ifelse(voter, valid(v085044a, c(1, 3, 7)) == 1, NA),
    feelings = avg(scale5(v083170x), 1 - scale5(v083171x)),
    hope = yes(v083172), ready = yes(v083173),
    aid = (7 - valid(v083137, 1:7)) / 6,
    jobs = yes(v085079a), hiring = yes(v085157),
    implicit = (1 + amp(x, 311) - amp(x, 335)) / 2,
    gay_rights = 1 - avg(scale5(v083211x), scale5(v083212x))
  ))
}

ratings <- function(x, trait) {
  cols <- if (trait == "work") c("v083207", "v085174") else c("v083208", "v085175")
  # Compare integer gaps before rescaling to avoid floating-point tie breaks.
  w <- 7 - as.matrix(x[paste0(cols, "a")])
  b <- 7 - as.matrix(x[paste0(cols, "b")])
  list(black = b, white = w, gap = w - b)
}
