source("R/data.R")
source("R/analysis.R")
dir.create("tabs", showWarnings = FALSE)
save_table <- function(x, name) write.csv(x, paste0("tabs/", name, ".csv"), row.names = FALSE)
traits <- c("work", "intelligence")
save_table(bind(lapply(seq(1992, 2004, 4), history_row)), "table1")
x <- panel()
y <- outcomes(x)
summary_tables <- bind(lapply(traits, descriptives, x = x))
for (i in 2:4) save_table(summary_tables[summary_tables$table == i, ], paste0("table", i))
save_table(bind(lapply(traits, area_shares, x = x)), "area_shares")
models <- function(y, keys, area = FALSE) {
  result <- bind(lapply(traits, function(trait) {
    bind(lapply(keys, slopes, x = x, y = y, trait = trait, area = area))
  }))
  result$holm_p <- p.adjust(result$paired_p, method = "holm")
  result
}
fits <- models(y, names(y))
save_table(fits, "tables5_6")
save_table(models(y, names(y), TRUE), "area_models")
strict <- outcomes(x, TRUE)
save_table(models(strict, "vote_pre"), "presidential_voters")
appendix <- supplement(x, strict)
save_table(appendix$stats, "tablesA1_A2")
save_table(appendix$timing, "tableA3")
source("R/prediction.R")
set.seed(2008)
areas <- sort(unique(x$v081205))
folds <- sample(rep(1:10, length.out = length(areas)))[match(x$v081205, areas)]
scores <- bind(lapply(traits, function(trait) {
  bind(lapply(names(y), prediction, x = x, y = y, trait = trait, folds = folds))
}))
save_table(scores, "prediction")
source("scripts/03_figure.R")
save_table(bind(lapply(traits, sensitivity, x = x)), "sensitivity")
source("scripts/04_note.R")

source("R/comparison.R")
area <- bind(lapply(c("higher", "equal", "lower"), function(item) {
  rows <- bind(lapply(traits, area_shares, x = x, item = item))
  rows$item <- item
  rows
}))
comparison <- compare_panels(area, read.csv("tabs/table7.csv"))
comparison$holm_p <- p.adjust(comparison$p, method = "holm")
save_table(comparison, "panel_comparison")
