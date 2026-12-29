test_that("calc_bmi gives the textbook value", {
  # 70 kg, 175 cm -> 22.86
  expect_equal(round(calc_bmi(70, 175), 2), 22.86)
})

test_that("calc_bmi returns NA for missing or non-positive inputs", {
  expect_true(is.na(calc_bmi(NA_real_, 170)))
  expect_true(is.na(calc_bmi(70, 0)))
  expect_true(is.na(calc_bmi(-5, 170)))
})

test_that("calc_bmi refuses vectors of different length", {
  expect_error(calc_bmi(c(70, 80), 170))
})

test_that("flag_implausible keeps NA as NA", {
  expect_equal(flag_implausible(c(10, 50, NA, 400), 25, 300),
               c(TRUE, FALSE, NA, TRUE))
})

test_that("clean_bmi removes implausible values and flags mismatches", {
  df <- data.frame(
    Weight = c(70, 10, 80, 90),
    Height = c(175, 170, 300, 180),
    BMI    = c(22.9, 3.5, 8.9, 35.0)   # last row recorded BMI is wrong
  )
  out <- clean_bmi(df)
  expect_equal(round(out$bmi_clean[1], 1), 22.9)
  expect_true(is.na(out$bmi_clean[2]))      # weight 10 kg is implausible
  expect_true(is.na(out$bmi_clean[3]))      # height 300 cm is implausible
  expect_false(out$bmi_mismatch[1])
  expect_true(out$bmi_mismatch[4])          # 90/1.8^2 = 27.8, not 35
})

test_that("clean_bmi stops when a column is missing", {
  expect_error(clean_bmi(data.frame(Weight = 70, Height = 175)), "BMI")
})

test_that("bmi_category uses WHO cut points with the lower bound included", {
  expect_equal(as.character(bmi_category(c(18.4, 18.5, 24.99, 25, 30))),
               c("Underweight", "Normal", "Normal", "Overweight", "Obese"))
})
