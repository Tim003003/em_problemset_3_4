# README_Problemset_3
Replication code by Tim Käch, Enea Bossart, Elias Estermann

Replication of Karlan, D. & List, J. A. (2007), "Does Price Matter in Charitable Giving? Evidence from a Large-Scale Natural Field Experiment", American Economic Review 97(5), 1774–1793. DOI 10.1257/aer.97.5.1774

Access to paper: https://isps.yale.edu/resource/does-price-matter-in-charitable-giving-evidence-from-a-large-scale-natural-field

The analysis uses the replication dataset by Karlan and List
(2007), version V1, from the AEA Data and Code Repository: https://www.openicpsr.org/openicpsr/project/113224/version/V1/view

Data used: AERtables1-5.dta, Access: [https://www.openicpsr.org/openicpsr/project/113224/version/V1/view](https://www.openicpsr.org/openicpsr/project/113224/version/V1/view?path=/openicpsr/113224/fcr:versions/V1/AERtables1-5.dta&type=file)

License: LICENSE.txt, The original license file is included in this repository. Access: [https://www.openicpsr.org/openicpsr/project/113224/version/V1/view](https://www.openicpsr.org/openicpsr/project/113224/version/V1/view?path=/openicpsr/113224/fcr:versions/V1/LICENSE.txt&type=file)

Copyright 2007 American Economic Association.

The raw data file is stored unchanged (AERtables1-5.dta). All data cleaning
is performed in 23451818_23451859_23453095_Replication_PS3.

**Replication scope**

We replicate Table 3, columns 1 and 2, using probit models.
Robustness checks use OLS linear probability models with HC1
standard errors and compare models with and without baseline
controls on the same complete-case sample.

**Software requirements**

R and RStudio are required for the instructions below.
RStudio normally includes Pandoc for rendering the HTML output. We used HTML Output instead of the previous LATEX configuration to avoid issues in reproduction.

Required R packages:
- foreign
- knitr
- rmarkdown

Install missing packages once:

```r
install.packages(c("foreign", "knitr", "rmarkdown"))
```

**How to reproduce the analysis**

1. Download the complete repository and extract it.
2. Keep AERtables1-5.dta and
   23451818_23451859_23453095_Replication_PS3.Rmd
   in the same folder.
3. Open the Rmd in RStudio and click Knit.

The Rmd runs the complete analysis from top to bottom.
No other analysis script needs to be run beforehand.

It imports the raw data, removes entirely empty records,
estimates the probit and OLS models, performs the robustness
and diagnostic checks, and generates the tables and figures.

**Generated output**

The output folder is created automatically.

| Result | File |
|---|---|
| Probit replication table | output/tables/main_report_table.csv |
| OLS robustness table | output/tables/robustness_report_table.csv |
| Donation rates figure | output/figures/fig1_response_rates.png |
| Treatment effects figure | output/figures/fig2_treatment_effects.png |

Additional checks are saved as CSV files in output/tables/.
Both figures are also saved as PDF files.

The HTML output is created beside the Rmd.
Software versions are recorded in output/software_versions.csv
and output/sessionInfo.txt.



