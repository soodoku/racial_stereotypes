a <- read.csv("tabs/area_shares.csv")
b <- subset(read.csv("tabs/table3.csv"), item == "higher")
rows <- sprintf(
  "%s & %d & %.2f & %.2f & %+.2f & [%+.3f, %+.3f] \\\\",
  c("Hardworking", "Intelligent"), b$n, b$acasi, b$oral, b$difference, a$lower, a$upper
)
writeLines(rows, "tabs/comparison.tex")
numbers <- c(
  independent = sum(fits$independent_p < .05), paired = sum(fits$paired_p < .05),
  adjusted = sum(fits$holm_p < .05), wins = sum(scores$difference < 0), total = nrow(scores)
)
writeLines(sprintf("\\newcommand{\\num%s}{%d}", names(numbers), numbers), "tabs/counts.tex")
