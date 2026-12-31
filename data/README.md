# Data and provenance

## American National Election Studies

The [ANES Data Center](https://electionstudies.org/data-center/) documents the time series studies. The [2008 study](https://electionstudies.org/data-center/2008-time-series-study/) identifies the May 19, 2015 release used here. For 1992–2004 the archived Stata files replace the portable SPSS files used by the original R code. All eight sample sizes and percentages match Table 1.

`make inputs` looks for the five exact Git objects in a sibling checkout of [partisan_gap](https://github.com/soodoku/partisan_gap/tree/dfe830b91d3ab57ac7d86cc15f50287097f6edfe/data/anes). Set `ANES_REPO` for a different checkout. Each missing object falls back to the same pinned revision on GitHub. The download is about 45 MB. The [manifest](../docs/inputs.tsv) gives the year, Git blob ID and filename. The script verifies the ID before renaming each download to `data/raw/YEAR.dta` and on every subsequent run.

## Original analysis

`make originals` fetches the five original [OSF files](https://osf.io/jdv7r/) into the ignored original directory and checks their [SHA-256 hashes](../docs/osf.tsv). The manuscript and [online supplement](https://www.gsood.com/research/papers/StereotypesAboutSDAppendix.pdf) used for the audit are in the [author's archive](https://github.com/soodoku/soodoku.github.io/tree/814185cf4b55a13cbdd38f259bae9153f39ef8c2/research/papers) as StereotypesAboutSD.pdf and StereotypesAboutSDAppendix.pdf. The replication note is a separate document.

## National Annenberg Election Survey

Obtain the 2008 **online** panel through [Annenberg data access](https://www.annenbergpublicpolicycenter.org/data-access/). Keep the files local. The replication uses the compact Stata release with these SHA-256 checksums.

- `data/raw/naes08_online_all_waves_data_compact.dta` — `9b45da438cb90b9e799e28df6debf20248e2889dd4f6cdbdccb1fcf1fa57b389`
- `data/raw/naes08_online_weights.dta` — `ce9a2bb5616702dc08a7fa5649565ea36b85189111473d87a83aa1732e16ad4f`

The alternative SPSS inputs from the original script are listed below. The SPSS route has only been tested with synthetic records.

- `data/raw/naes08-online-all-waves-data-full.sav`
- `data/raw/naes08-online-weights.sav`

Run `make naes`. The script selects only the required columns, checks the respondent key in each file, matches weights by RKEY, and compares available-case percentages with complete pairs. It checks all 12 published percentages, 13,115 eligible cases and 12,871 complete cases, and verifies the paired standard errors independently from numeric codes. The telephone sample has different questions and respondents.

## Outputs

The [analysis driver](../scripts/99_run_all.R) writes aggregate CSV files to [tabs](../tabs) and a plot to [figs](../figs). Tables 2–4 take private minus oral, and Tables 5–6 take oral minus private. Table 4 columns count the percentage with a higher rating in that mode. Table 2 is on a 0–1 scale. Other share differences are in percentage points. Regression coefficients are in outcome units or log odds, depending on the outcome.

For a local missingness and key audit, run `Rscript scripts/05_audit_data.R` and inspect `data/derived/audit.csv` using respondent ID as the key. Both raw and derived respondent files are excluded from Git.

For the [scale and timing checks](../docs/audit.md#how-much-does-the-online-benchmark-depend-on-the-scale-and-timing), run `Rscript scripts/08_waves.R` with the same NAES files. This also regenerates Table 7. The earlier comparison requires White reference codes in all three waves, both group ratings for the trait each time, and WT_345. The two-wave comparison uses WT_45. In the [output](../tabs/naes_checks.csv), higher and lower refer to ratings of White relative to Black people.
