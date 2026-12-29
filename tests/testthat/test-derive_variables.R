make_fake <- function() {
  data.frame(
    Age = c(19, 25, 45, 70, 80, 35),
    PregnantNow = c(NA, NA, "Yes", NA, NA, NA),
    Diabetes = factor(c("No", "Yes", "No", NA, "Yes", "No"), levels = c("No", "Yes")),
    Gender = c("male", "female", "female", "male", "male", "female"),
    PhysActive = factor(c("Yes", "No", "Yes", "No", NA, "Yes"), levels = c("No", "Yes")),
    Poverty = c(1, 2, 0.5, NA, 3, 5),
    Weight = c(70, 80, 60, 90, 85, 55),
    Height = c(175, 165, 160, 180, 170, NA),
    BMI = c(22.9, 29.4, 23.4, 27.8, 29.4, NA)
  )
}

test_that("derive_variables codes diabetes and income correctly", {
  d <- derive_variables(clean_bmi(make_fake()))
  expect_equal(d$diabetes, c(0L, 1L, 0L, NA, 1L, 0L))
  expect_equal(d$low_income, c(1L, 0L, 1L, NA, 0L, 0L))
})

test_that("build_cohort applies each rule and the flow table adds up", {
  res <- build_cohort(derive_variables(clean_bmi(make_fake())))
  flow <- res$flow
  # age rule drops the 19- and 80-year-olds; pregnancy drops 1;
  # unknown diabetes drops 1; missing BMI drops 1
  expect_equal(flow$n_removed[-1], c(2, 1, 1, 1))
  expect_equal(nrow(res$cohort), 1)
  expect_equal(flow$n_remaining[1] - sum(flow$n_removed[-1]),
               tail(flow$n_remaining, 1))
})

test_that("missing_summary counts NA values", {
  ms <- missing_summary(make_fake(), c("Poverty", "Height"))
  expect_equal(ms$n_missing, c(1L, 1L))
  expect_equal(ms$pct_missing, c(16.7, 16.7))
})
