# Functions for cleaning weight, height and BMI.
# Each function does one job and can be reused in other studies.

#' Calculate BMI from weight (kg) and height (cm)
#'
#' @param weight_kg numeric vector of weights in kilograms
#' @param height_cm numeric vector of heights in centimetres
#' @return numeric vector of BMI values (kg/m^2); NA when either input is
#'   missing or not positive
calc_bmi <- function(weight_kg, height_cm) {
  stopifnot(is.numeric(weight_kg), is.numeric(height_cm))
  if (length(weight_kg) != length(height_cm)) {
    stop("weight_kg and height_cm must be the same length")
  }
  height_m <- height_cm / 100
  bmi <- weight_kg / height_m^2
  bmi[is.na(weight_kg) | is.na(height_cm) | weight_kg <= 0 | height_cm <= 0] <- NA_real_
  bmi
}

#' Flag biologically implausible values
#'
#' Returns TRUE when a value falls outside [lower, upper]. Missing values
#' return NA so they are not counted as either plausible or implausible.
flag_implausible <- function(x, lower, upper) {
  stopifnot(is.numeric(x), lower < upper)
  x < lower | x > upper
}

#' Clean BMI in an adult data set
#'
#' Steps (see docs/decision_log.md for why):
#' 1. set implausible weight (< 25 or > 300 kg) and height (< 120 or > 230 cm) to NA
#' 2. recalculate BMI from the cleaned weight and height
#' 3. flag rows where the recorded BMI differs from the recalculated BMI by > 1
#' 4. use the recalculated BMI; set BMI < 12 or > 80 to NA
#'
#' @param df data frame with columns Weight (kg), Height (cm) and BMI
#' @return df with new columns weight_clean, height_clean, bmi_clean and
#'   bmi_mismatch (TRUE/FALSE/NA)
clean_bmi <- function(df) {
  needed <- c("Weight", "Height", "BMI")
  missing_cols <- setdiff(needed, names(df))
  if (length(missing_cols) > 0) {
    stop("clean_bmi() needs columns: ", paste(missing_cols, collapse = ", "))
  }

  weight <- df$Weight
  height <- df$Height
  weight[flag_implausible(weight, 25, 300) %in% TRUE] <- NA_real_
  height[flag_implausible(height, 120, 230) %in% TRUE] <- NA_real_

  bmi_calc <- calc_bmi(weight, height)
  bmi_calc[flag_implausible(bmi_calc, 12, 80) %in% TRUE] <- NA_real_

  df$weight_clean <- weight
  df$height_clean <- height
  df$bmi_clean <- bmi_calc
  df$bmi_mismatch <- abs(df$BMI - bmi_calc) > 1
  df
}

#' Group adult BMI into WHO categories
#'
#' @param bmi numeric BMI values
#' @return ordered factor: Underweight (< 18.5), Normal (18.5 to < 25),
#'   Overweight (25 to < 30), Obese (30+)
bmi_category <- function(bmi) {
  cut(bmi,
      breaks = c(-Inf, 18.5, 25, 30, Inf),
      labels = c("Underweight", "Normal", "Overweight", "Obese"),
      right = FALSE,
      ordered_result = TRUE)
}
