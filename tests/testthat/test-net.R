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

test_that("signed steps recover the counts, ties and average gap for each interview", {
  dist <- read.csv("../../tabs/gap_distribution.csv")
  shares <- subset(read.csv("../../tabs/table3.csv"), item == "equal")
  sizes <- read.csv("../../tabs/gap_size.csv")
  for (key in c("work", "intelligence")) {
    for (mode in c("private", "oral")) {
      d <- subset(dist, trait == key & interview == mode)
      m <- subset(shares, trait == key)
      expect_equal(sum(d$n), m$n)
      expect_equal(sum(d$percent), 100)
      expect_equal(d$percent[d$steps == 0], if (mode == "private") m$acasi else m$oral)
      expect_equal(sum(d$steps * d$percent) / 100, sizes[[mode]][sizes$trait == key])
    }
  }
})

test_that("repeated equality and large gaps match independent tabulations", {
  cells <- read.csv("../../tabs/transitions.csv")
  dist <- read.csv("../../tabs/gap_distribution.csv")
  eq <- read.csv("../../tabs/equality.csv")
  for (key in c("work", "intelligence")) {
    d <- subset(dist, trait == key)
    x <- subset(eq, trait == key)
    ties <- subset(cells, trait == key & acasi == "Equal" & oral == "Equal")
    expect_equal(x$percent[x$measure == "both"], ties$percent)
    large <- subset(d, abs(steps) >= 3)
    change <- sum(large$percent * ifelse(large$interview == "private", 1, -1))
    expect_equal(x$percent[x$measure == "large_change"], change)
    expect_equal(x$percent[x$measure == "within_one"], sum(d$percent[d$interview == "private" & abs(d$steps) <= 1]))
  }
})
