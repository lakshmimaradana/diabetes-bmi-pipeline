# Data dictionary

Source: `NHANESraw` from the NHANES R package (Project MOSAIC), which repackages the
public CDC National Health and Nutrition Examination Survey, cycles 2009-10 and 2011-12.

## Source variables used

| Variable | Type | Description |
|---|---|---|
| ID | integer | Participant ID |
| Age | integer | Age in years at screening (top-coded at 80) |
| Gender | factor | female / male |
| Race1 | factor | Black, Hispanic, Mexican, White, Other |
| Weight | numeric | Measured weight, kg |
| Height | numeric | Measured standing height, cm |
| BMI | numeric | Body mass index as recorded, kg/m² |
| Diabetes | factor | Ever told by a health professional they have diabetes (Yes/No) |
| PhysActive | factor | Does moderate or vigorous sports, fitness or recreation (Yes/No) |
| Poverty | numeric | Ratio of family income to the poverty guideline (0 to 5) |
| PregnantNow | factor | Currently pregnant (Yes/No/Unknown) |
| WTMEC2YR | numeric | 2-year exam weight |
| SDMVPSU | integer | Masked primary sampling unit |
| SDMVSTRA | integer | Masked stratum |

## Derived variables

| Variable | Created in | Definition |
|---|---|---|
| weight_clean | `clean_bmi()` | Weight, set to NA if < 25 or > 300 kg |
| height_clean | `clean_bmi()` | Height, set to NA if < 120 or > 230 cm |
| bmi_clean | `clean_bmi()` | weight_clean / (height_clean/100)², set to NA if < 12 or > 80 |
| bmi_mismatch | `clean_bmi()` | TRUE when recorded BMI differs from bmi_clean by more than 1 |
| bmi_cat | `derive_variables()` | WHO adult categories: Underweight < 18.5, Normal 18.5 to < 25, Overweight 25 to < 30, Obese 30+ |
| diabetes | `derive_variables()` | 1 = Diabetes "Yes", 0 = "No", NA = unknown |
| age_group | `derive_variables()` | 20-39, 40-59, 60-79 |
| sex | `derive_variables()` | factor, reference = female |
| phys_active | `derive_variables()` | 1 = PhysActive "Yes", 0 = "No" |
| low_income | `derive_variables()` | 1 = Poverty ratio < 1.3, 0 = 1.3 or higher |
| wt4yr | report | WTMEC2YR / 2 (two cycles combined) |
| in_cohort | report | TRUE when the participant passes all `build_cohort()` rules |
