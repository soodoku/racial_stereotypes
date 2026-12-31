# Workbook rows follow a different outcome order from Tables 5 and 6.
sheet <- readxl::read_excel("original/Calculation_p_values.xlsx", col_names = letters[1:8])
fits <- read.csv("tabs/tables5_6.csv")
first <- c(37, 45, 53, 61, 69, 77, 85, 92, 99, 106, 114)
index <- c(5:10, 1:4, 11)
rows <- c(first, first + 3)
fit <- fits[c(index, index + 12), ]
result <- data.frame(
  row = rows, trait = fit$trait, outcome = fit$outcome,
  sheet_acasi = as.numeric(sheet$b[rows]), r_acasi = fit$acasi,
  sheet_oral = as.numeric(sheet$b[rows + 1]), r_oral = fit$oral,
  sheet_p = as.numeric(sheet$g[rows + 1]), r_independent_p = fit$independent_p, r_paired_p = fit$paired_p
)
stopifnot(all(is.finite(result$sheet_p)))
write.csv(result, "tabs/workbook.csv", row.names = FALSE)
mismatch <- abs(result$sheet_p - result$r_independent_p) > 1e-5
stopifnot(identical(result$row[mismatch], 109), abs(sheet$e[21] - .0082) < 1e-8)
