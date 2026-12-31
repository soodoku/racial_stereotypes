# What changed between interviews?

The [article](https://journals.sagepub.com/doi/full/10.1177/0049124119875959) reports a larger share rating White people higher in private interviews. The ANES records reproduce that comparison. They also show more people rating Black people higher in private. The most pronounced change was in the share giving equal ratings.

## Main estimates and scope

| Question | Evidence and population | What it measures |
|---|---|---|
| Did the shares decline over time? | [Table 1](../tabs/table1.csv), four separate ANES samples of non-Hispanic White respondents | Weighted prevalence, conditional on answering both group questions. Both series rose in 2000 before falling again. |
| Were responses different? | [Means](../tabs/table2.csv), [shares](../tabs/table3.csv) and [direction of movement](../tabs/table4.csv) for people answering in both 2008 interviews | A within-person change across two dates and two interview modes. |
| Which reports predict other answers? | [Tables 5–6](../tabs/tables5_6.csv), two traits and 12 outcomes | Separate weighted slopes on the same people, plus a new [prediction comparison](../tabs/prediction.csv). Neither comparison measures truthfulness directly. |
| Could attitudes have changed? | [Table 7](../tabs/table7.csv), 12,871 people interviewed online both times | A same-mode time comparison in another population on a different scale. The share rating White people higher declined on both traits. |
| Does the interview interval matter? | [Tables A1–A2](../tabs/tablesA1_A2.csv) and [A3](../tabs/tableA3.csv) | Linear association of elapsed days with the square root of absolute change. A weak association cannot exclude recall that remains constant over the interval. |

The study randomized trait order. Every ANES respondent answered privately before the election and orally afterward. To identify a privacy effect, we would need to compare interview modes at the same time under otherwise comparable conditions. Treating the Annenberg change as the ANES time effect requires an additional assumption that changes would have been equal across surveys. A 101-point scale also gives respondents many more ways to avoid a tie than the seven-point ANES scale.

## Numbers that affect interpretation

**Sampling uncertainty.** Table 3's original analysis weights each respondent by V080102a. Taking paired differences reproduces the two reported p-values of .018 after rounding. As a sensitivity check, we also group people by primary sampling area within sampling stratum (V081205 and V081206). We retain the full post-election design before restricting to the study population. The 2,102 positive-weight records cover 94 areas in nine strata, giving 85 design degrees of freedom. This is a first-stage approximation to the multistage design.

| Share rating White people higher | Difference, points | Original SE | Area SE | Area p | 95% interval, points |
|---|---:|---:|---:|---:|---:|
| Hardworking | 4.372 | 1.837 | 2.200 | .05014 | −0.003 to 8.748 |
| Intelligent | 4.214 | 1.784 | 1.966 | .03493 | 0.305 to 8.122 |

The estimated size stays the same. The hard-work interval now includes zero by a very small margin. [Leaving out one of 82 contributing areas at a time](../tabs/sensitivity.csv) gives 3.64–5.34 and 3.37–4.97 points. Without weights the estimates are 4.74 and 4.83. In the opposite direction, the shares rating Black people higher rise from 3.21% to 8.46% for hard work and from 1.75% to 3.38% for intelligence. Thus a shift in the prevalence of unequal answers can coexist with small changes in average gaps. Table 2's gap equals (White rating − Black rating + 6) / 12. A tie is 0.5.

**Regressions on the same people.** All 48 slopes agree with the printed coefficients within 0.0051 and all 24 model sample sizes match. The [workbook](../tabs/workbook.csv) adds the two squared standard errors when comparing slopes. That assumes zero covariance. We fit both regressions together, giving each mode its own intercept and slope and grouping the two observations for each respondent. The variance of the difference subtracts twice the covariance. A separate test reconstructs the paired standard error from respondents' weighted residuals for the hard-work and presidential-feelings model.

For that comparison the oral and private slopes are −0.773 and −0.470. The difference is −0.303, with a paired 95% interval of −0.447 to −0.159. The independent formula gives p = .00357 and the paired test gives .000038. The linear models use outcome units and the binary models use log odds.

| Method for the 24 slope differences | Below .05 | Below .05 after Holm adjustment |
|---|---:|---:|
| Original independent formula applied to the refitted slopes | 9 | — |
| Paired by respondent | 12 | 6 |
| Paired with [area clustering](../tabs/area_models.csv) | 11 | 7 |

Holm's procedure accounts for the chance of finding at least one apparent difference among 24 tests. The choice to treat all 24 as one family is an additional sensitivity analysis.

**Held-out prediction.** A large slope can reflect the spread of a predictor. To test prediction directly, we put entire sampling areas in ten groups, fit on nine, and scored the remaining group. The two modes use identical outcomes, respondents and folds. The score averages squared errors using the study weights. For binary outcomes this is the Brier score. Oral ratings have lower error in 23 of 24 comparisons. The median change in error is −0.00146. For preferential hiring and intelligence the private score is lower by 0.00012. This exploratory exercise uses one split and overlapping outcomes. The 24 signs are dependent, and some outcomes were measured before the oral interview, so this is a comparison of associations with held-out responses.

## Reconciliation by source

- **Table 4.** For ratings of White people's intelligence the journal prints 0.28 points. Printed shares give 28.16 − 27.34 = 0.82, also in workbook cell E21. Subtracting before rounding gives 0.8124 points (95% interval −4.41 to 6.04). The Stata code at lines 499–510 reverses the intelligence gap for its change indicators. Using White minus Black consistently reproduces the published 19.62% and 27.71% in their stated order.
- **Table 5.** The vote-intention regressions keep everyone with a nonmissing V085044 after exclusions. Three usable cases said they did not vote for president. Applying the presidential-voter restriction used for Appendix A1 reduces both samples from 720 to 717. The [restricted](../tabs/presidential_voters.csv) hard-work slopes are −4.41 and −3.11 versus −4.38 and −3.12. The election was in 2008. The journal's vote-choice paragraph says 2016.
- **Workbook.** The independent formula reproduces 21 of 22 spreadsheet p-values within 0.00001. Rows 109–110 use −3.136 and −3.876 for post-election vote and intelligence, giving .584. The data give −2.789 and −3.595, consistent with Table 5, giving .516 under the same formula. Thermometer entries use the opposite sign in the workbook, which leaves the two-sided tests unchanged. The other two comparisons appear in the Stata file.
- **Appendix.** Table A2 labels 53.84 days and SD 19.96 as weighted. They match the unweighted calculation. The weighted figures are 54.78 and 19.98. The four timing slopes, standard errors and sample sizes reproduce at printed precision. The output reports unweighted shape statistics alongside weighted means and standard deviations.
- **Table 7.** The OSF script uses separate available cases for each margin. Its three weighted chi-square calls test association across waves. People can give highly consistent answers while the overall share stays exactly the same. A test of change instead uses the difference between each person's two indicators. The [R implementation](../R/naes.R) reports both sets of margins and the paired test on respondents with all eight answers. All 28,985 respondent IDs match the weights file one to one. Of 13,115 people classified as White by SE01 in both waves, 244 lack all eight ratings. The remaining 12,871 have every rating, so available-case and paired margins coincide. All 12 percentages reproduce. The online codebook defines zero as the most favorable rating and 999 as skipped. SE01 identifies the reference group for these questions and can differ from the general demographic classification.

### Table 7 paired changes

These are pre-election minus post-election percentage points using WT_45. Positive values mean the share fell after the election. We treat people as independent and responses within person as paired. The standard errors use the variation across people in their weighted changes. The [script](../scripts/07_naes.R) independently checks the survey estimates against direct calculations from the eight numeric items.

| Trait | Group rated higher | Before | After | Change | 95% interval | Paired p |
|---|---|---:|---:|---:|---:|---:|
| Hardworking | White | 50.61 | 47.17 | 3.44 | 1.82 to 5.05 | .000030 |
| Hardworking | Equal | 29.30 | 30.92 | −1.62 | −3.18 to −0.06 | .041 |
| Hardworking | Black | 20.09 | 21.91 | −1.81 | −3.29 to −0.34 | .016 |
| Intelligent | White | 46.88 | 45.05 | 1.83 | 0.19 to 3.46 | .028 |
| Intelligent | Equal | 31.92 | 32.41 | −0.49 | −2.11 to 1.13 | .557 |
| Intelligent | Black | 21.20 | 22.55 | −1.34 | −2.88 to 0.19 | .087 |

The journal marks all six changes at p < .001. Only the first meets that threshold in the paired analysis. Both changes discussed in the article for rating White people higher remain below .05 individually. The evidence for a time trend in intelligence ratings is weaker than reported. The third and sixth changes differ by 0.01 point from subtraction of rounded percentages. The archive does not document all six original tests, so we cannot trace every significance mark to a specific command.

## Sample and measurement checks

The [sample flow](../tabs/flow.csv) starts with 2,322 unique IDs. The first race mention selects 1,198, the non-Hispanic criterion leaves 1,136, and 1,040 completed both interviews. Missing all four items in either wave removes 31. Of these, [27](../tabs/nonresponse.csv) refused every item in at least one wave. The remaining four had other missing responses. Trait-specific completion leaves 991 and 994. Excluding eight people with a second race mention gives 4.46 and 4.10 points. The estimates condition on response and do not recover missing opinions.

Historical files use the original year-specific eligibility and mode filters. The direction of the intelligence scale changes after 1992. All eight Table 1 counts and percentages reproduce. For 2008, integer differences preserve ties, the candidate thermometer models require both waves, and implicit attitude scores allow at most one missing trial per group of 24. Only 529 people provided a usable fair-jobs answer, partly because the survey routed the question by interest. Its association applies to that selected group. All reported regressions are bivariate. The study has no randomized mode assignment, instrumental variable, discontinuity, or untreated ANES time series.

The reference materials are the [article](https://doi.org/10.1177/0049124119875959), the June 2019 author manuscript, its supplement, the [OSF scripts and workbook](https://osf.io/jdv7r/), and the [ANES releases](../data/README.md). The estimates here are independent R calculations. We did not execute Stata or alter the historical files.

## How much does the online benchmark depend on the scale and timing?

Gaurav Sood’s early NAES analysis used the three-wave panel weights as well as the two-wave weights. These new [paired comparisons](../tabs/naes_checks.csv) build on that choice. Positive numbers mean the share fell over time. All changes are percentage points.

| Equal ratings | Hard work | Intelligence |
|---|---:|---:|
| Waves 4 minus 5, original scale (12,871) | −1.62 | −0.49 |
| Same people, rounded to seven positions | −3.54 | −2.83 |
| Effect of rounding, with 95% interval | −1.92 [−3.59, −0.25] | −2.35 [−4.05, −0.64] |
| Waves 3 minus 4, three-wave respondents (2,613) | −2.58 | −5.19 |
| Waves 4 minus 5, same three-wave respondents | +1.46 | +1.40 |

Rounding the 0–100 answers to the nearest of seven evenly spaced positions turns some small gaps into ties. It makes the online increase in ties larger and leaves less of the ANES increase unexplained. It cannot tell us what people would have chosen on an actual seven-point scale.

Even with online interviews throughout, changes in ties differed across intervals. The later minus earlier change was +4.04 points for work (95% interval −2.17 to 10.26) and +6.59 for intelligence (0.35 to 12.83). Wave 3 ran from April to August 2008, Wave 4 from August to Election Day and Wave 5 through January 2009. The windows differ in length and events. ANES has no matching earlier change to test whether the surveys tracked each other.

Each interval uses the variation across people in their weighted, centered changes, allowing for repeated answers by the same person. We use normal 95% intervals without adjustment for the multiple exploratory comparisons. The three-wave results apply to a smaller group with different weights. Comparing them directly to the full panel mixes sample and timing differences.
