source("scripts/07_naes.R")
source("R/waves.R")
third <- c("rkey", "se01_3", "sb01_3", "sb02_3", "sb04_3", "sb05_3")
if (endsWith(files[1], ".dta")) {
  extra <- haven::read_dta(files[1], col_select = tidyselect::all_of(third))
  wt3 <- haven::read_dta(files[2], col_select = c("rkey", "wt_345"))
} else {
  extra <- haven::read_sav(files[1], col_select = tidyselect::all_of(toupper(third)))
  wt3 <- haven::read_sav(files[2], col_select = c("RKEY", "WT_345"))
}
names(extra) <- toupper(names(extra))
names(wt3) <- toupper(names(wt3))
stopifnot(identical(extra$RKEY, responses$RKEY), identical(wt3$RKEY, weights$RKEY))
d <- sample_data
idx <- match(d$RKEY, extra$RKEY)
d <- cbind(d, extra[idx, setdiff(names(extra), "RKEY")])
d$white3 <- as.numeric(d$SE01_3) %in% 1:2
d$wt345 <- as.numeric(wt3$WT_345[match(d$RKEY, wt3$RKEY)])
checks <- bind(lapply(c("work", "intelligence"), wave_checks, d = d))
stopifnot(max(abs(subset(checks, contrast == "original")$change - result$difference)) < 1e-8)
write.csv(checks, "tabs/naes_checks.csv", row.names = FALSE)
