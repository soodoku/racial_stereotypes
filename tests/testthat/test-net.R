test_that("the transition matrix recovers both sets of weighted margins", {
  cells <- read.csv("../../tabs/transitions.csv")
  margins <- read.csv("../../tabs/table3.csv")
  net <- read.csv("../../tabs/net.csv")
  for (key in c("work", "intelligence")) {
    z <- subset(cells, trait == key)
    m <- subset(margins, trait == key)
    expect_equal(sum(z$n), unique(m$n))
    for (mode in c("acasi", "oral")) {
      totals <- tapply(z$percent, z[[mode]], sum)
      expect_equal(as.numeric(totals[c("White higher", "Equal", "Black higher")]), m[[mode]])
    }
    u <- subset(net, trait == key)
    expect_equal(u$difference[u$measure == "anes_unequal"], -m$difference[2])
    expect_equal(u$difference[u$measure == "anes_net"], m$difference[1] - m$difference[3])
  }
})

test_that("original units and group contributions recover the published gap scale", {
  sizes <- read.csv("../../tabs/gap_size.csv")
  means <- subset(read.csv("../../tabs/table2.csv"), item == "gap")
  expect_equal(sizes$trait, means$trait)
  expect_equal(sizes$normalized, means$difference)
  expect_equal(sizes$change, sizes$white_change - sizes$black_change)
  expect_equal(sizes$change, sizes$private - sizes$oral)
  expect_equal(sizes$oral, 12 * means$oral - 6)
})
