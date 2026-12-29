# Variable derivation and cohort construction.

#' Derive analysis variables
#'
#' @param df NHANES-style data frame (after clean_bmi())
#' @return df with diabetes (0/1), age_group, bmi_cat, sex, phys_active (0/1),
#'   low_income (0/1, poverty ratio < 1.3)
derive_variables <- function(df) {
  df$diabetes <- ifelse(is.na(df$Diabetes), NA_integer_,
                        as.integer(df$Diabetes == "Yes"))
  df$age_group <- cut(df$Age,
                      breaks = c(20, 40, 60, 80),
                      labels = c("20-39", "40-59", "60-79"),
                      right = FALSE)
  df$bmi_cat <- bmi_category(df$bmi_clean)
  df$sex <- factor(df$Gender, levels = c("female", "male"))
  df$phys_active <- ifelse(is.na(df$PhysActive), NA_integer_,
                           as.integer(df$PhysActive == "Yes"))
  df$low_income <- ifelse(is.na(df$Poverty), NA_integer_,
                          as.integer(df$Poverty < 1.3))
  df
}

#' Build the analysis cohort and record how many rows each rule removes
#'
#' Rules, applied in order:
#'   1. age 20 to 79 (NHANES top-codes age at 80)
#'   2. not currently pregnant
#'   3. diabetes status known
#'   4. cleaned BMI available
#'
#' @param df data frame after derive_variables()
#' @return list(cohort = data frame, flow = data frame of step, n_remaining,
#'   n_removed)
build_cohort <- function(df) {
  steps <- list(
    "Age 20 to 79"            = function(d) d[!is.na(d$Age) & d$Age >= 20 & d$Age <= 79, ],
    "Not currently pregnant"  = function(d) d[is.na(d$PregnantNow) | d$PregnantNow != "Yes", ],
    "Diabetes status known"   = function(d) d[!is.na(d$diabetes), ],
    "Cleaned BMI available"   = function(d) d[!is.na(d$bmi_clean), ]
  )

  flow <- data.frame(step = "All participants", n_remaining = nrow(df),
                     n_removed = NA_integer_, stringsAsFactors = FALSE)
  current <- df
  for (name in names(steps)) {
    before <- nrow(current)
    current <- steps[[name]](current)
    flow <- rbind(flow, data.frame(step = name, n_remaining = nrow(current),
                                   n_removed = before - nrow(current)))
  }
  rownames(current) <- NULL
  list(cohort = current, flow = flow)
}

#' Count and percent missing for each variable
missing_summary <- function(df, vars) {
  out <- data.frame(
    variable = vars,
    n_missing = vapply(vars, function(v) sum(is.na(df[[v]])), integer(1)),
    stringsAsFactors = FALSE
  )
  out$pct_missing <- round(100 * out$n_missing / nrow(df), 1)
  rownames(out) <- NULL
  out
}
