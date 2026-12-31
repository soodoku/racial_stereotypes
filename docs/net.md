# Does the balance shift toward White people?

Gaurav Sood pointed out that more people rated Black people higher in the private interview, too. His question motivates two measures. **Net** gives +1 for White higher, −1 for Black higher and zero for equal, then multiplies the average by 100. **Mean gap** gives a six-step advantage six times the weight of a one-step advantage. Both use private before the election minus oral afterward.

| ANES change | Hard work | Intelligence |
|---|---:|---:|
| White higher, percentage points | +4.37 | +4.21 |
| Black higher, percentage points | +5.25 | +1.63 |
| Either higher, points (95% interval) | +9.62 [5.88, 13.37] | +5.84 [2.58, 9.11] |
| Net, points | −0.88 [−6.82, 5.06] | +2.58 [−2.62, 7.79] |
| Mean gap, seven-point scale units | +0.079 [−0.033, 0.191] | +0.154 [0.045, 0.263] |

For intelligence, the average gap tilts toward White people in private even though the net count is imprecise. For work, the small net count hides large movements in both directions.

## What the same people said about hard work

Each cell is a weighted percent of all 991 pairs. Rows give the earlier private rating and columns the later oral rating.

| Private / oral | Black higher | Equal | White higher |
|---|---:|---:|---:|
| Black higher | 0.37 | 4.54 | 3.55 |
| Equal | 1.20 | 33.08 | 7.91 |
| White higher | 1.64 | 14.20 | 33.50 |

For example, 14.20% went from White higher to equal and 7.91% went the other way. Another 3.55% went directly from Black higher to White higher. See [both transition tables and counts](../tabs/transitions.csv).

## How much looks like a time trend?

In the all-online Annenberg panel, the pre-election net exceeded the post-election net by 5.25 points for work and 3.17 for intelligence. Subtracting those changes from ANES gives **−6.13 [−12.63, 0.37]** and **−0.59 [−6.45, 5.28]**. This comparison follows Sood’s 2015 proposal. It needs comparable underlying changes across panels despite different scales, timing and samples. Even then, calling a mode difference bias requires knowing which answers better reflect respondents’ views.

[Code](../scripts/10_net.R) runs during make analysis and writes [estimates](../tabs/net.csv). ANES uses each person's change and the survey's strata and sampling areas. For Annenberg the three changes sum to zero. Twice the sum of the two directional variances minus the tie variance therefore gives the variance of their difference. The [restricted-data check](../scripts/07_naes.R) verifies this directly using each person’s answers. We add variances across independent surveys and use a Welch–Satterthwaite approximation for degrees of freedom. Intervals are pointwise for these exploratory comparisons.
