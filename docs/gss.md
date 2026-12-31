# Do survey contact strategies change reported racial stereotypes?

Gaurav Sood suggested checking both directions of unequal ratings and the net difference against other datasets. This retrospective extension uses the General Social Survey (GSS). The main outcome is equal hard-work ratings because both years asked the question. Intelligence is available here only in 2022. The net and between-year comparisons follow inspection of the year-specific results.

NORC randomly assigned addresses to start with a mailed web invitation or an interviewer visit. Either group could switch modes. We compare respondents by **assigned strategy**. Sorting by actual mode would also sort people by their willingness to answer online.

## What changed?

All entries are web-first minus in-person-first in percentage points. Net is the share rating White people higher minus the share rating Black people higher. We calculate this score for each person before estimating uncertainty.

| Trait and year | Pairs | White higher | Black higher | Equal (95% interval) | Net (95% interval) |
|---|---:|---:|---:|---:|---:|
| Work 2022 | 1,451 | +3.80 | +2.25 | −6.05 [−12.16, 0.06] | +1.55 [−5.72, 8.82] |
| Work 2024 | 1,323 | −2.37 | −0.28 | +2.65 [−4.14, 9.44] | −2.10 [−8.16, 3.97] |
| Intelligence 2022 | 1,445 | +3.88 | −0.38 | −3.50 [−9.86, 2.86] | +4.27 [−0.74, 9.28] |

In 2022, 66.22% tied on work in the in-person-first arm and 60.17% in the web-first arm. In 2024 the figures were 62.11% and 64.76%. The [difference between years](../tabs/gss_years.csv) is +8.70 points (95% interval −0.44 to +17.84, two-sided p = .062). The data allow a common effect and substantial differences. They give little basis for claiming equivalence.

[Giving each year equal weight](../tabs/gss_average.csv), ties changed by −1.70 points [−6.27, 2.87] and net by −0.27 [−5.01, 4.46]. Counting the size of each gap gives −0.005 [−0.104, 0.094] on the original seven-point scale.

## How much of the ANES difference could we see?

Among people with both ratings, web-first assignment increased web completion by 17.57 points in 2022 and 16.06 in 2024. Suppose switching to web had the same effect as the entire ANES private-minus-oral difference (−9.62 points), all other modes were equivalent, and contact strategy affected answers only through web completion, with no differential selection. Then [multiplication](../tabs/gss_benchmark.csv) predicts −1.69 and −1.55 points. The average prediction of −1.62 is close to −1.70. Both zero and that prediction fit each year's interval. This exercise treats the ANES number as fixed for illustration. ANES changed time and mode together, and private audio interviews differ from web questionnaires.

## Who answered?

We use non-Hispanic White baseline respondents on ballots A and B. Of 3,544 and 3,309 assigned respondents, 1,482 and 1,368 qualify before item missingness. We exclude the AmeriSpeak supplements. We use MODESEQUENCE for assignment and MODE = 4 for completed web interviews. WORKWHTS and WORKBLKS run from hard-working to lazy. INTLWHTS and INTLBLKS run from unintelligent to intelligent.

[Diagnostics and all estimates](../tabs/gss.csv) include the unweighted comparison, age, education, sex and missing pairs. In 2022 web-first respondents reported 0.48 more years of schooling [0.11, 0.85]. Assignment can affect who responds. Even assigning all missing pairs to ties in one arm and unequal ratings in the other puts the observed work contrast between −8.44 and −3.56 in 2022 and between −0.09 and +5.62 in 2024. These extremes address item missingness only. They omit sampling error and tell us nothing about people who never participated.

The R survey package uses WTSSNRPS, VSTRAT and nested VPSU before restricting to the analysis group. We check each fitted difference against direct weighted means. Intervals use 1.96 standard errors and treat years as independent. Secondary comparisons have no multiplicity correction.

## Reproduce

Run `make analysis` for the ANES reference, then `sh scripts/gss.sh` and `Rscript scripts/09_gss.R`. The downloader verifies SHA-256 hashes of the [NORC Stata files](https://gss.norc.org/get-the-data/stata.html). Set GSS_CACHE to a directory containing 2022.zip and 2024.zip to reuse downloads. Only aggregates are tracked. See the [2022 codebook](https://gss.norc.org/content/dam/gss/get-documentation/pdf/codebook/GSS%202022%20Codebook.pdf), [2024 codebook](https://gss.norc.org/content/dam/gss/get-documentation/pdf/codebook/GSS%202024%20Codebook%20R3a.pdf) and [NORC report 140](https://gss.norc.org/content/dam/gss/get-documentation/pdf/reports/methodological-reports/GSS%20MR140%20Sequential%20Data%20Collection%20Designs.pdf).
