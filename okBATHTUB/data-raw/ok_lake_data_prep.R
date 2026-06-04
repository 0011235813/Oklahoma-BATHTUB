# =============================================================================
# okBATHTUB — Lake monitoring data preparation (v0.1.11+)
#
# Builds the `all_lakes` calibration data frame (one row per lake-station-year)
# from the static OWRB AWQMS lake export, replacing the v0.1.10 live-database
# pull. Sourcing this file leaves `all_lakes` in the calling environment.
#
# Reproducibility: the raw export is large (~20 MB) and not bundled. Set its
# path via the OKBATHTUB_LAKE_DATA environment variable; otherwise the OWRB
# working-copy default is used.
#
# Source export: OWRB AWQMS "All_Lake_Data" (long format, one row per
# measurement). Growing-season (May-Oct) records of the BATHTUB core
# parameters are aggregated to annual means per monitoring station.
#
# Output columns (per lake-station-year):
#   lake_name, monitoring_location_id, sample_year,
#   tp_ugl,  tp_n,  tn_ugl,  tn_n,
#   chla_ugl, chla_n, secchi_m, secchi_n
#
# Dependencies: dplyr, tidyr, readr, stringr
# =============================================================================

local({
  library(dplyr); library(tidyr); library(readr); library(stringr)

  lake_data_path <- Sys.getenv(
    "OKBATHTUB_LAKE_DATA",
    unset = file.path(
      Sys.getenv("USERPROFILE"),
      "OneDrive - State of Oklahoma", "Documents", "R code",
      "Lake Codes", "OWRB", "All_Lake_Data.csv"
    )
  )
  stopifnot("Raw lake data CSV not found" = file.exists(lake_data_path))

  # OWRB AWQMS characteristic name -> short parameter
  PARAM_MAP <- c(
    "Phosphorus"                              = "tp",
    "Total Nitrogen"                          = "tn",
    "Chlorophyll a, corrected for pheophytin" = "chla",
    "Secchi"                                  = "secchi"
  )
  # Canonical-unit conversion from the export's reported units:
  #   Phosphorus  mg/L  -> ug/L  (x1000)
  #   Total N     mg/L  -> ug/L  (x1000)
  #   Chl-a       mg/m3 == ug/L  (x1)
  #   Secchi      cm    -> m      (x0.01)
  CONV <- c(tp = 1000, tn = 1000, chla = 1, secchi = 0.01)
  GROW_MONTHS <- 5:10

  raw <- read_csv(lake_data_path, show_col_types = FALSE, progress = FALSE)

  obs <- raw %>%
    transmute(
      monitoring_location_id = as.character(Monitoring_Location_ID),
      lake_name = str_trim(str_remove(`Monitoring Location Name`,
                                      ",\\s*Site\\s*\\d+.*$")),
      sample_year = suppressWarnings(as.integer(Year)),
      month       = suppressWarnings(as.integer(Month)),
      param       = unname(PARAM_MAP[`Characteristic Name`]),
      result      = suppressWarnings(as.numeric(Result))
    ) %>%
    filter(!is.na(param), !is.na(result), result > 0,
           month %in% GROW_MONTHS) %>%
    mutate(value = result * CONV[param])

  # Growing-season annual means + sample counts per station-year-parameter
  sy <- obs %>%
    group_by(monitoring_location_id, lake_name, sample_year, param) %>%
    summarise(mean = mean(value), n = n(), .groups = "drop")

  all_lakes <<- sy %>%
    pivot_wider(names_from = param, values_from = c(mean, n),
                values_fill = 0) %>%
    rename(tp_ugl = mean_tp, chla_ugl = mean_chla,
           secchi_m = mean_secchi, tn_ugl = mean_tn,
           tp_n = n_tp, chla_n = n_chla, secchi_n = n_secchi, tn_n = n_tn)

  message(sprintf(
    "ok_lake_data_prep: built all_lakes = %d lake-station-years across %d lakes",
    nrow(all_lakes), dplyr::n_distinct(all_lakes$lake_name)))
})
