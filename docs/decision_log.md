# Decision log

Each analytic choice, why it was made, and where it lives in the code.

| # | Decision | Reason | Where |
|---|---|---|---|
| 1 | Adults aged 20 to 79 only | Adult BMI cut points do not apply to children; NHANES top-codes age at 80, so exact age is unknown above that | `build_cohort()` |
| 2 | Exclude currently pregnant participants | Pregnancy weight gain distorts BMI | `build_cohort()` |
| 3 | Weight limits 25 to 300 kg, height 120 to 230 cm | Values outside these ranges are almost always entry or unit errors in adults; limits are wide on purpose so real extremes are kept | `clean_bmi()` |
| 4 | Recalculate BMI instead of trusting the recorded field | Makes BMI depend only on cleaned inputs; the mismatch flag shows whether the recorded field was consistent (it was: 0 mismatches) | `clean_bmi()` |
| 5 | BMI kept only between 12 and 80 | Values outside are not physiologically plausible for adults | `clean_bmi()` |
| 6 | WHO BMI categories, lower bound included (e.g. 25.0 is Overweight) | Standard definition; tested in `test-clean_bmi.R` | `bmi_category()` |
| 7 | Low income = poverty ratio < 1.3 | Common NHANES cut point (roughly the SNAP eligibility line) | `derive_variables()` |
| 8 | Survey design built on all participants, then subset to the cohort | Subsetting the data before building the design gives wrong standard errors | report section 5 |
| 9 | Exam weight divided by 2 | Two 2-year cycles are combined, following NCHS guidance | report section 5 |
| 10 | Complete-case model, plus a sensitivity model without income | Income is missing for 8.9% of the cohort; the BMI odds ratios barely change (4.22 vs 4.37 for obese), so missing income does not drive the result | report section 6 |
| 11 | quasibinomial family in `svyglm()` | Avoids warnings about non-integer weighted counts; gives the same estimates as binomial | report section 6 |
| 12 | Survival and mixed models shown on `survival::diabetic` | NHANES is cross-sectional (no follow-up time); the diabetic retinopathy data has time to event and two eyes per patient | report sections 7-8 |
| 13 | `cluster(id)` in the Cox model and a random intercept in `glmer()` | The two eyes of one patient are not independent | report sections 7-8 |
