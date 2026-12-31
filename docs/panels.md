# How much did ratings change in a panel that stayed online?

Gaurav Sood proposed subtracting the Annenberg panel's change from the ANES change in his April 2015 draft of this project (pp. 10–11). His analysis used the same respondents at both dates. This extension uses the final samples, carries sampling error from both surveys through the subtraction, and examines all three ways of ranking the groups. It is a retrospective analysis.

In 2008, ANES respondents answered privately before the election and orally after it. The National Annenberg Election Survey (NAES) stayed online. Each row gives the percentage before minus the percentage after, in points, among non-Hispanic White respondents with complete ratings. The residual subtracts the second survey's change from the first using unrounded estimates.

| Trait | Rating | ANES | NAES | Residual | 95% interval |
|---|---|---:|---:|---:|---:|
| Hardworking | White higher | 4.37 | 3.44 | 0.94 | −3.72 to 5.59 |
| | Equal | −9.62 | −1.62 | −8.00 | −12.05 to −3.95 |
| | Black higher | 5.25 | −1.81 | 7.07 | 4.30 to 9.83 |
| Intelligent | White higher | 4.21 | 1.83 | 2.39 | −1.84 to 6.61 |
| | Equal | −5.84 | −0.49 | −5.36 | −8.99 to −1.72 |
| | Black higher | 1.63 | −1.34 | 2.97 | 0.54 to 5.41 |

The largest differences concern equal ratings. For hard work, the share giving equal ratings rose eight points more in ANES. About seven of those eight points correspond to the larger decline in the share rating Black people higher. These are changes in shares. They do not identify which people switched categories.

## What would change the interpretation?

If ANES had stayed private, would its percentages have moved as much as Annenberg's? Only under that assumption can the residual measure the effect of keeping the interview private at the second date. The panels differ in recruitment, field dates and response scales. The first ANES private interview also involved an interviewer, unlike the online panel. There is only one pre-election observation in ANES.

A difference in underlying trends of just 0.94 points for work or 2.39 for intelligence would fully account for the White-higher point estimate. Both intervals include zero even assuming identical trends. For equal ratings, the underlying rise in ANES would have to exceed Annenberg's by 8.00 and 5.36 points to explain the estimates. An excess rise of 3.95 or 1.72 points, respectively, would already bring zero into the individual intervals. These thresholds describe sensitivity to a fixed offset. They do not bound the offset empirically.

## Calculation

The [R code](../R/comparison.R) treats the panels as independent. Within each, it uses one weighted change per respondent. ANES uses primary sampling areas and strata with 85 design degrees of freedom. NAES uses the Wave 4–5 weights and 12,871 independent respondents. We add the two variance estimates and use a Welch–Satterthwaite approximation for the interval. Those intervals cover sampling error only. The [six contrasts](../tabs/panel_comparison.csv) include individual p-values and Holm adjustments across all six. Both equal-rating contrasts and the hard-work Black-higher contrast remain below .05 after adjustment. The three categories sum to 100%, so their changes sum to zero.

Run `make analysis` to combine the ANES records with [the published aggregate replication](../tabs/table7.csv). With authorized NAES inputs, run `make naes` first to regenerate that file.
