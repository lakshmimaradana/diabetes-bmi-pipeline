# Run all tests from the project folder:  Rscript tests/testthat.R
library(testthat)
for (f in list.files("R", full.names = TRUE, pattern = "\\.R$")) source(f)
test_dir("tests/testthat", reporter = "summary", stop_on_failure = TRUE)
