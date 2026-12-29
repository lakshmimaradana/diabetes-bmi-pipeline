# diabetes-bmi-pipeline

A small, reproducible R pipeline on public NHANES data (2009-2012): clean weight,
height and BMI, build an adult cohort with a documented flow table, handle missing
data, and estimate how BMI relates to diagnosed diabetes with a survey-weighted
logistic regression. A second part shows survival analysis (Kaplan-Meier, Cox) and
a mixed-effects model on R's built-in Diabetic Retinopathy Study data.

**Report:** `analysis/report.html` (open in a browser)

## Key results

- Diagnosed diabetes: about 4% at normal BMI vs. about 18% with obesity (weighted).
- Adjusted odds ratio for obesity vs. normal BMI: 4.2 (95% CI 3.0 to 6.0).
- Laser treatment hazard ratio for severe vision loss: 0.46 (95% CI 0.34 to 0.61).

## Project layout

```
R/
  clean_bmi.R          calc_bmi(), flag_implausible(), clean_bmi(), bmi_category()
  derive_variables.R   derive_variables(), build_cohort(), missing_summary()
tests/
  testthat.R           runs all tests
  testthat/            20 unit tests for the functions above
analysis/
  report.qmd           Quarto report (source)
  report.html          rendered report
docs/
  data_dictionary.md   source and derived variables
  decision_log.md      every analytic choice and the reason for it
data/
  NHANESraw.rda        from the NHANES R package (Project MOSAIC, GPL)
```

## Run it from scratch

Requires R 4.3+ and Quarto.

```r
install.packages(c("dplyr", "ggplot2", "survey", "survival", "lme4",
                   "broom", "tidyr", "testthat", "knitr", "rmarkdown"))
```

```
Rscript tests/testthat.R                 # 20 tests should pass
quarto render analysis/report.qmd        # rebuilds analysis/report.html
```

## Notes

- The functions are written to be reused: each does one job, checks its inputs,
  and is covered by tests (including edge cases such as missing values and
  boundary BMI values).
- AI tools (Claude Code) were used to help write code and documentation; every
  function is unit-tested and every number in the report was checked against
  the model output.
