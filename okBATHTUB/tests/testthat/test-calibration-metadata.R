# tests/testthat/test-calibration-metadata.R
# Regression tests pinning calibration metadata to the values in
# data-raw/ok_calibration_coefficients_v0111.csv, produced by
# data-raw/ok_recalibration.R (the source of truth as of v0.1.11).
#
# If you intentionally recalibrate, update both .oklahoma_coefficients()
# in R/okBATHTUB-package.R AND these tests. The CSV is the source of
# truth; this test ensures the function and the CSV cannot silently
# diverge.

test_that("Cross Timbers Chl-a metadata matches calibration report", {
  c <- okBATHTUB:::.oklahoma_coefficients("Cross Timbers")
  expect_equal(c$chla_intercept, 0.2462, tolerance = 1e-4)
  expect_equal(c$chla_slope,     0.6436, tolerance = 1e-4)
  expect_equal(c$chla_r_squared, 0.383,  tolerance = 1e-3)
  expect_equal(c$chla_n_obs,     136L)
  expect_equal(c$chla_n_lakes,   20L)
  expect_equal(c$chla_source,    "oklahoma_ecoregion_crosstimbers")
})

test_that("Cross Timbers Secchi metadata matches calibration report", {
  c <- okBATHTUB:::.oklahoma_coefficients("Cross Timbers")
  expect_equal(c$secchi_intercept,  0.4612, tolerance = 1e-4)
  expect_equal(c$secchi_slope,     -0.5649, tolerance = 1e-4)
  expect_equal(c$secchi_r_squared,  0.324,  tolerance = 1e-3)
  expect_equal(c$secchi_n_obs,      136L)
  expect_equal(c$secchi_n_lakes,    20L)
  expect_equal(c$secchi_source,     "oklahoma_ecoregion_crosstimbers")
})

test_that("Cross Timbers Chl-a and Secchi share the same sample size", {
  # The joint TP+Chl-a+Secchi filter in ok_recalibration.R guarantees this
  c <- okBATHTUB:::.oklahoma_coefficients("Cross Timbers")
  expect_equal(c$chla_n_obs,   c$secchi_n_obs)
  expect_equal(c$chla_n_lakes, c$secchi_n_lakes)
})

test_that("Central Great Plains metadata matches calibration report", {
  c <- okBATHTUB:::.oklahoma_coefficients("Central Great Plains")
  expect_equal(c$chla_intercept,   -0.3032, tolerance = 1e-4)
  expect_equal(c$chla_slope,        0.9597, tolerance = 1e-4)
  expect_equal(c$chla_r_squared,    0.682,  tolerance = 1e-3)
  expect_equal(c$chla_n_obs,        26L)
  expect_equal(c$chla_n_lakes,      13L)
  expect_equal(c$chla_source,       "oklahoma_ecoregion_centralgreatplains")
  expect_equal(c$secchi_intercept,  0.6147, tolerance = 1e-4)
  expect_equal(c$secchi_slope,     -0.5532, tolerance = 1e-4)
  expect_equal(c$secchi_n_obs,      26L)
  expect_equal(c$secchi_n_lakes,    13L)
})

test_that("Ozark Highlands falls back to pooled (below support threshold)", {
  # Under the corrected assignments Ozark Highlands has too few
  # complete-data lakes for an ecoregion-specific fit, so both
  # regressions use the Oklahoma statewide pooled coefficients.
  c <- okBATHTUB:::.oklahoma_coefficients("Ozark Highlands")
  expect_equal(c$chla_source,   "oklahoma_pooled")
  expect_equal(c$secchi_source, "oklahoma_pooled")
})

test_that("Statewide pooled fallback metadata matches calibration report", {
  c <- okBATHTUB:::.oklahoma_coefficients(NULL)
  expect_equal(c$chla_intercept,    0.2987, tolerance = 1e-4)
  expect_equal(c$chla_slope,        0.5929, tolerance = 1e-4)
  expect_equal(c$chla_r_squared,    0.295,  tolerance = 1e-3)
  expect_equal(c$chla_n_obs,        186L)
  expect_equal(c$chla_n_lakes,      48L)
  expect_equal(c$chla_source,       "oklahoma_pooled")

  expect_equal(c$secchi_intercept,  0.3908, tolerance = 1e-4)
  expect_equal(c$secchi_slope,     -0.4917, tolerance = 1e-4)
  expect_equal(c$secchi_r_squared,  0.274,  tolerance = 1e-3)
  expect_equal(c$secchi_n_obs,      186L)
  expect_equal(c$secchi_n_lakes,    48L)
})

test_that("Arkansas Valley falls back to statewide pooled (turbidity)", {
  c <- okBATHTUB:::.oklahoma_coefficients("Arkansas Valley")
  # Arkansas Valley has too few complete-data lakes (and turbidity
  # decouples TP -> Chl-a), so both regressions use the pooled fit.
  expect_equal(c$chla_source,   "oklahoma_pooled")
  expect_equal(c$secchi_source, "oklahoma_pooled")
})

test_that("Unknown ecoregion falls back to statewide pooled with a message", {
  expect_message(
    c <- okBATHTUB:::.oklahoma_coefficients("Fake Ecoregion 99"),
    "pooled"
  )
  expect_equal(c$chla_source, "oklahoma_pooled")
})

test_that("Per-ecoregion sample sizes do not exceed the pooled total", {
  pooled <- okBATHTUB:::.oklahoma_coefficients(NULL)
  for (eco in c("Cross Timbers", "Central Great Plains")) {
    c <- okBATHTUB:::.oklahoma_coefficients(eco)
    expect_lte(c$chla_n_obs,   pooled$chla_n_obs,
               label = paste(eco, "Chl-a n <= pooled"))
    expect_lte(c$chla_n_lakes, pooled$chla_n_lakes,
               label = paste(eco, "Chl-a lakes <= pooled"))
    expect_lte(c$secchi_n_obs,   pooled$secchi_n_obs,
               label = paste(eco, "Secchi n <= pooled"))
    expect_lte(c$secchi_n_lakes, pooled$secchi_n_lakes,
               label = paste(eco, "Secchi lakes <= pooled"))
  }
})
