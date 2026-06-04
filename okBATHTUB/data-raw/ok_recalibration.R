# =============================================================================
# okBATHTUB — Oklahoma Coefficient Recalibration (v0.1.11)
#
# Fits the Oklahoma "oklahoma" empirical coefficients per EPA Level III
# ecoregion, using the CORRECTED (spatial-join) ecoregion assignments.
#
# Pipeline:
#   1. source("data-raw/ok_lake_data_prep.R")  -> all_lakes (lake-station-year)
#   2. join data-raw/lake_ecoregion_lookup.csv -> eco_l3_name per lake
#      (produced by data-raw/ok_ecoregion_assignment.R)
#   3. filter to complete core-3 station-years (TP, Chl-a, Secchi; n >= 3 each)
#   4. fit log-log OLS per ecoregion + statewide pooled
#   5. cascade:
#        ecoregion-specific  if  n_lakes >= 5  AND  n_obs >= 15  AND  R^2 >= 0.25
#        else                    statewide pooled ("oklahoma_pooled")
#        else                    Walker (1996) defaults
#
# Two regressions (log-log OLS):
#   log10(Chl-a)  = a + b * log10(TP)
#   log10(Secchi) = a + b * log10(Chl-a)
#
# Output: data-raw/ok_calibration_coefficients_v0111.csv (source of truth for
#         the values transcribed into .oklahoma_coefficients()).
#
# Author note: okBATHTUB is independent open-source research software
# developed by Jordon Henderson on personal time and personal equipment.
#
# Dependencies: dplyr, tidyr, readr
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(readr)
})

# ---- thresholds -------------------------------------------------------------
MIN_LAKES_ECO <- 5L     # hard floor: < 5 complete-data lakes -> pooled
MIN_OBS_ECO   <- 15L
MIN_R2_ECO    <- 0.25
WALKER <- list(chla   = list(intercept = -1.136, slope =  1.449),
               secchi = list(intercept =  0.616, slope = -0.473))

# ---- 1-2. data --------------------------------------------------------------
source("data-raw/ok_lake_data_prep.R")          # defines all_lakes

lookup <- read_csv("data-raw/lake_ecoregion_lookup.csv",
                   show_col_types = FALSE, progress = FALSE) %>%
  select(lake_name, eco_l3_code, eco_l3_name)

all_lakes <- all_lakes %>% left_join(lookup, by = "lake_name")

# ---- 3. complete core-3 calibration set -------------------------------------
calib <- all_lakes %>%
  filter(!is.na(eco_l3_name),
         tp_ugl  > 0, tp_n     >= 3,
         chla_ugl > 0, chla_n   >= 3,
         secchi_m > 0, secchi_n >= 3) %>%
  mutate(log_tp     = log10(tp_ugl),
         log_chla   = log10(chla_ugl),
         log_secchi = log10(secchi_m))

message(sprintf("Calibration set: %d lake-station-years across %d lakes",
                nrow(calib), n_distinct(calib$lake_name)))

# ---- 4. fit helper ----------------------------------------------------------
fit_loglog <- function(df, xcol, ycol) {
  n_obs <- nrow(df); n_lakes <- n_distinct(df$lake_name)
  if (n_obs < 3) return(list(intercept = NA_real_, slope = NA_real_,
                             r_squared = NA_real_, n_obs = n_obs, n_lakes = n_lakes))
  f <- lm(reformulate(xcol, ycol), data = df); s <- summary(f)
  list(intercept = unname(coef(f)[1]), slope = unname(coef(f)[2]),
       r_squared = s$r.squared, n_obs = n_obs, n_lakes = n_lakes)
}

chla_pool   <- fit_loglog(calib, "log_tp",   "log_chla")
secchi_pool <- fit_loglog(calib, "log_chla", "log_secchi")

# ---- 5. cascade -------------------------------------------------------------
resolve <- function(eco_fit, pool, walker) {
  accept <- !is.na(eco_fit$intercept) && !is.na(eco_fit$r_squared) &&
            eco_fit$n_lakes >= MIN_LAKES_ECO &&
            eco_fit$n_obs   >= MIN_OBS_ECO &&
            eco_fit$r_squared >= MIN_R2_ECO
  if (accept)
    return(list(intercept = eco_fit$intercept, slope = eco_fit$slope,
                source = "oklahoma_ecoregion", r_squared = eco_fit$r_squared,
                n_obs = eco_fit$n_obs, n_lakes = eco_fit$n_lakes))
  if (!is.na(pool$intercept))
    return(list(intercept = pool$intercept, slope = pool$slope,
                source = "oklahoma_pooled", r_squared = pool$r_squared,
                n_obs = pool$n_obs, n_lakes = pool$n_lakes))
  list(intercept = walker$intercept, slope = walker$slope,
       source = "walker_1996", r_squared = NA_real_, n_obs = 0L, n_lakes = 0L)
}

ecoregions <- sort(unique(calib$eco_l3_name))
rows <- lapply(ecoregions, function(e) {
  d  <- calib %>% filter(eco_l3_name == e)
  rc <- resolve(fit_loglog(d, "log_tp",   "log_chla"),   chla_pool,   WALKER$chla)
  rs <- resolve(fit_loglog(d, "log_chla", "log_secchi"), secchi_pool, WALKER$secchi)
  data.frame(
    ecoregion = e,
    chla_intercept = rc$intercept, chla_slope = rc$slope, chla_source = rc$source,
    chla_r_squared = rc$r_squared, chla_n_obs = rc$n_obs, chla_n_lakes = rc$n_lakes,
    secchi_intercept = rs$intercept, secchi_slope = rs$slope, secchi_source = rs$source,
    secchi_r_squared = rs$r_squared, secchi_n_obs = rs$n_obs, secchi_n_lakes = rs$n_lakes,
    stringsAsFactors = FALSE)
})
final <- bind_rows(rows)

# Append the pooled row explicitly for transcription/provenance.
final <- bind_rows(final, data.frame(
  ecoregion = "Statewide (pooled)",
  chla_intercept = chla_pool$intercept, chla_slope = chla_pool$slope,
  chla_source = "oklahoma_pooled", chla_r_squared = chla_pool$r_squared,
  chla_n_obs = chla_pool$n_obs, chla_n_lakes = chla_pool$n_lakes,
  secchi_intercept = secchi_pool$intercept, secchi_slope = secchi_pool$slope,
  secchi_source = "oklahoma_pooled", secchi_r_squared = secchi_pool$r_squared,
  secchi_n_obs = secchi_pool$n_obs, secchi_n_lakes = secchi_pool$n_lakes,
  stringsAsFactors = FALSE))

message("\n=== v0.1.11 FINAL COEFFICIENTS ===")
print(final %>% transmute(
  ecoregion,
  chla_a = round(chla_intercept, 4), chla_b = round(chla_slope, 4),
  chla_src = chla_source, chla_R2 = round(chla_r_squared, 3), chla_n = chla_n_obs,
  sec_a = round(secchi_intercept, 4), sec_b = round(secchi_slope, 4),
  sec_src = secchi_source, sec_R2 = round(secchi_r_squared, 3)), row.names = FALSE)

write_csv(final, "data-raw/ok_calibration_coefficients_v0111.csv")
message("\nWrote data-raw/ok_calibration_coefficients_v0111.csv")
