# The Impact of Social Desirability Pressures on Whites’ Endorsement of Racial Stereotypes

**A Comparison Between Oral and ACASI Reports in a National Survey**

Tobias H. Stark, Floor M. van Maaren, Jon A. Krosnick, and Gaurav Sood
*Sociological Methods & Research* 51(2), 605–631 (2022)

[Article](https://doi.org/10.1177/0049124119875959) · [Original materials](https://osf.io/jdv7r/) · [Replication note](ms/main.pdf) · [Statistical audit](docs/audit.md) · [Data](data/README.md)

## How far apart did respondents rate Black and White people?

In the 2008 American National Election Studies (ANES), non-Hispanic White respondents rated Black and White people on hard work and intelligence. They answered privately using audio computer-assisted self-interviewing (ACASI) before the election and spoke to an interviewer afterward.

**Even in private, 52.7% gave identical intelligence ratings.** The [95% interval](tabs/equality.csv) runs from 49.2% to 56.1%. Another 21.7% put the groups one step apart on a seven-point scale. Counting both directions, 74.3% rated the groups within one step on intelligence and 69.1% did so on hard work.

**42.7% gave equal intelligence ratings in both interviews.** Of those who rated the groups equally aloud, 73% had already done so privately. [How this bears on Sniderman and Carmines’s argument](docs/net.md#what-do-equal-ratings-tell-us).

When respondents drew a distinction, it usually favored their own group. Among those who gave unequal intelligence ratings in private, 92.9% rated White people higher. The gaps could be substantial, too. About one in seven respondents put the groups at least three steps apart on intelligence. [See the full distribution](docs/net.md#how-far-apart-were-the-ratings).

## Can researchers use oral interviews?

For predicting other answers, oral ratings performed well in this study. For estimating how often people report large gaps, the choice matters. On intelligence, 14.6% put the groups three or more steps apart in private and 7.5% did so aloud. Both interviews took place in person. What changed was how respondents answered and when.

**Respondents gave equal ratings less often in the private interview.** More people rated White people higher, and more rated Black people higher. For hard work, the share giving equal ratings fell by 9.62 percentage points across the comparison. The two directions account for 4.37 and 5.25 points of that difference.

![Weighted distributions of relative ratings in the two interviews](figs/ratings.png)

## What the replication finds

| Share rating White people higher | Private, before | Oral, after | Private minus oral | 95% interval in points¹ |
|---|---:|---:|---:|---:|
| Hardworking, 991 pairs | 49.34% | 44.97% | +4.37 points | −0.003 to 8.75 |
| Intelligent, 994 pairs | 43.96% | 39.74% | +4.21 points | 0.31 to 8.12 |

¹ [Sampling-area sensitivity analysis](tabs/area_shares.csv). The [original weight-only calculation](tabs/table3.csv) gives intervals of 0.77 to 7.98 and 0.71 to 7.72 points.

The average intelligence gap favoring White people was 0.70 rating steps orally and 0.86 privately. The difference of **0.154 steps is 0.0129 on the paper’s 0–1 scale**, about 0.13 of the oral gap’s standard deviation. [See the calculation](docs/net.md#how-large-is-the-intelligence-difference).

[Net differences and individual switches](docs/net.md) show how often respondents rated Black people higher as well. Counting both directions gives −0.88 points for hard work and +2.58 for intelligence.

Oral ratings predicted other survey answers more closely in [23 of 24 held-out comparisons](tabs/prediction.csv). Some gains were very small. Both interview mode and time changed together, so the survey cannot separate the effects of privacy, the election, and having answered once before. Neither interview provides a direct measure of honesty.

The R workflow rebuilds Tables 1–7 and A1–A3 from survey records. The [audit](docs/audit.md) documents discrepancies and additional checks. **[Table 7](tabs/table7.csv) reproduces all 12 percentages and the 12,871 complete cases.** Testing changes within respondents gives p < .001 for one of six comparisons. The article marks all six at that level.

## Reproduce

With R, Git, curl and Make installed, run these commands from the repository root.

```sh
make restore
make check
make workbook
make paper
```

The first two restore the pinned R packages, verify the ANES files, regenerate tables and the figure, run tests and lint the code. The workbook target checks the original OSF files and compares spreadsheet calculations to R. The paper target builds the replication note with XeLaTeX and latexmk. The analysis runs entirely in R. For Linux checks in a standard Rocker container, run `make ci-docker`.

See [data sources and file layout](data/README.md) for the separate `make naes` target.
