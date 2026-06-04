# =============================================================================
# okBATHTUB — Ecoregion Assignment for Oklahoma Lake Monitoring Stations
#
# AUTHORITATIVE WORKFLOW (v0.1.11+).
#
# This script assigns EPA Level III ecoregions to Oklahoma lakes by spatial
# join: each monitoring station's coordinates are intersected with the
# bundled EPA Level III ecoregion polygons (inst/extdata/ok_eco_l3/), and
# each lake is assigned the ecoregion of the majority of its stations.
#
# It REPLACES the hardcoded geographic lookup used through v0.1.10, which
# relied on a non-standard ecoregion code/name scheme (e.g. code 25 ->
# "Central Great Plains", code 27 -> "Central Oklahoma/Texas Plains", the
# latter not being a real EPA Level III region). A forensic audit found 38
# of 78 calibration lakes assigned to the wrong ecoregion under that scheme.
# This script uses the authoritative EPA US_L3CODE / US_L3NAME values.
#
# Shipped in data-raw/ as provenance for the bundled
# data/ok_lake_ecoregions.rda; NOT run at install or load time.
#
# Author note: okBATHTUB is independent open-source research software
# developed by Jordon Henderson on personal time and personal equipment.
#
# -----------------------------------------------------------------------------
# INPUTS
#   1. Raw lake monitoring export (long format), one row per measurement.
#      Default path resolved from the OKBATHTUB_LAKE_DATA environment
#      variable; falls back to the OWRB working copy. Required columns
#      (from the OWRB AWQMS "All_Lake_Data" export):
#        Monitoring_Location_ID, Monitoring Location Name, Lake, Site,
#        Year, Characteristic Name, Result, Result Unit, Latitude, Longitude
#   2. Bundled EPA Level III ecoregion shapefile:
#        inst/extdata/ok_eco_l3/ok_eco_l3.shp
#
# OUTPUTS (written to data-raw/)
#   lake_ecoregion_lookup.csv         -- one row per lake, with ecoregion
#   ecoregion_summary.csv             -- summary by ecoregion
#   station_ecoregion_assignments.csv -- one row per monitoring station
#
# Dependencies: sf, dplyr, readr, stringr
# =============================================================================

library(sf)
library(dplyr)
library(readr)
library(stringr)

# -----------------------------------------------------------------------------
# 0. PATHS
# -----------------------------------------------------------------------------

# Raw monitoring export. Override with Sys.setenv(OKBATHTUB_LAKE_DATA = "...").
lake_data_path <- Sys.getenv(
  "OKBATHTUB_LAKE_DATA",
  unset = file.path(
    Sys.getenv("USERPROFILE"),
    "OneDrive - State of Oklahoma", "Documents", "R code",
    "Lake Codes", "OWRB", "All_Lake_Data.csv"
  )
)
stopifnot("Raw lake data CSV not found" = file.exists(lake_data_path))

# Bundled EPA Level III shapefile (relative to package root).
shp_path <- "inst/extdata/ok_eco_l3/ok_eco_l3.shp"
if (!file.exists(shp_path)) {
  shp_path <- system.file("extdata", "ok_eco_l3", "ok_eco_l3.shp",
                          package = "okBATHTUB")
}
stopifnot("EPA L3 shapefile not found" = nzchar(shp_path) && file.exists(shp_path))

out_dir <- "data-raw"

# Characteristic-name -> short parameter map (OWRB AWQMS export vocabulary).
PARAM_MAP <- c(
  "Phosphorus"                              = "tp",
  "Total Nitrogen"                          = "tn",
  "Chlorophyll a, corrected for pheophytin" = "chla",
  "Secchi"                                  = "secchi"
)

# Growing season = May-October (Walker 1996); surface grab samples.
GROW_MONTHS <- 5:10

# =============================================================================
# 1. READ + TIDY RAW MONITORING DATA
# =============================================================================

message("Reading raw lake monitoring export...")
raw <- read_csv(lake_data_path, show_col_types = FALSE, progress = FALSE)

# Normalise the columns we need; derive lake_name by stripping ", Site N".
obs <- raw %>%
  transmute(
    monitoring_location_id   = as.character(Monitoring_Location_ID),
    monitoring_location_name = `Monitoring Location Name`,
    lake_name = str_trim(str_remove(`Monitoring Location Name`,
                                    ",\\s*Site\\s*\\d+.*$")),
    sample_year = suppressWarnings(as.integer(Year)),
    month       = suppressWarnings(as.integer(Month)),
    characteristic = `Characteristic Name`,
    result      = suppressWarnings(as.numeric(Result)),
    unit        = `Result Unit`,
    latitude    = suppressWarnings(as.numeric(Latitude)),
    longitude   = suppressWarnings(as.numeric(Longitude))
  ) %>%
  mutate(param = unname(PARAM_MAP[characteristic])) %>%
  filter(!is.na(param),
         !is.na(result), result > 0,
         !is.na(latitude), !is.na(longitude),
         month %in% GROW_MONTHS)

message(sprintf("Growing-season observations of mapped parameters: %d", nrow(obs)))

# =============================================================================
# 2. STATION COORDINATE TABLE  +  PER-STATION PARAMETER YEAR COVERAGE
# =============================================================================

# One representative coordinate per station.
stations <- obs %>%
  group_by(monitoring_location_id) %>%
  summarise(
    monitoring_location_name = first(monitoring_location_name),
    lake_name = first(lake_name),
    latitude  = median(latitude,  na.rm = TRUE),
    longitude = median(longitude, na.rm = TRUE),
    .groups = "drop"
  )

# Years of data per parameter per station (distinct sample years present).
station_yrs <- obs %>%
  distinct(monitoring_location_id, param, sample_year) %>%
  count(monitoring_location_id, param, name = "yrs") %>%
  tidyr::pivot_wider(names_from = param, values_from = yrs,
                     values_fill = 0, names_prefix = "yrs_")

stations <- stations %>%
  left_join(station_yrs, by = "monitoring_location_id") %>%
  mutate(across(starts_with("yrs_"), ~ tidyr::replace_na(.x, 0L)))

# Core-parameter calibration flag (proxy for the v0.1.10 "Tier 1" tag).
# NOTE: the static export lacks orthophosphate / TSS / temperature profiles,
# so the original 7-parameter tier cannot be reproduced. We flag stations
# meeting the three CORE BATHTUB parameters (TP, Chl-a, Secchi) at >= 3 years
# each, and document this as a core-calibration proxy.
stations <- stations %>%
  mutate(core_calib = (yrs_tp >= 3 & yrs_chla >= 3 & yrs_secchi >= 3))

message(sprintf("Stations with coordinates: %d  (across %d lakes)",
                nrow(stations), n_distinct(stations$lake_name)))

# =============================================================================
# 3. SPATIAL JOIN — assign EPA Level III ecoregion to each station
# =============================================================================

message("Reading bundled EPA Level III shapefile...")
eco <- st_read(shp_path, quiet = TRUE) %>%
  st_transform(4326) %>%
  select(eco_l3_code = US_L3CODE, eco_l3_name = US_L3NAME)

stations_sf <- st_as_sf(stations,
                        coords = c("longitude", "latitude"),
                        crs = 4326, remove = FALSE)

message("Running point-in-polygon join...")
stations_eco <- st_join(stations_sf, eco, join = st_within, left = TRUE)

# Nearest-feature fallback for any station just outside a polygon edge.
miss <- which(is.na(stations_eco$eco_l3_code))
if (length(miss) > 0) {
  message(sprintf("Nearest-feature fallback for %d border station(s)...",
                  length(miss)))
  nn <- st_nearest_feature(stations_sf[miss, ], eco)
  stations_eco$eco_l3_code[miss] <- eco$eco_l3_code[nn]
  stations_eco$eco_l3_name[miss] <- eco$eco_l3_name[nn]
}

stations_eco <- stations_eco %>%
  st_drop_geometry() %>%
  mutate(eco_l3_code = as.character(eco_l3_code),
         eco_l3_name = as.character(eco_l3_name))

# =============================================================================
# 4. LAKE-LEVEL LOOKUP — collapse multi-station lakes (majority ecoregion)
# =============================================================================

message("Building lake-level lookup table...")

mode_chr <- function(x) {
  x <- x[!is.na(x)]
  if (!length(x)) return(NA_character_)
  names(sort(table(x), decreasing = TRUE))[1]
}

lake_ecoregion_lookup <- stations_eco %>%
  group_by(lake_name) %>%
  summarise(
    eco_l3_code    = mode_chr(eco_l3_code),
    eco_l3_name    = mode_chr(eco_l3_name),
    n_sites_total  = n(),
    n_sites_tier1  = sum(core_calib, na.rm = TRUE),  # core-calibration proxy
    latitude       = mean(latitude,  na.rm = TRUE),
    longitude      = mean(longitude, na.rm = TRUE),
    max_yrs_tp     = max(yrs_tp,     na.rm = TRUE),
    max_yrs_chla   = max(yrs_chla,   na.rm = TRUE),
    max_yrs_secchi = max(yrs_secchi, na.rm = TRUE),
    max_yrs_tn     = max(yrs_tn,     na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(eco_l3_name, lake_name)

# =============================================================================
# 5. ECOREGION SUMMARY
# =============================================================================

ecoregion_summary <- lake_ecoregion_lookup %>%
  filter(!is.na(eco_l3_code)) %>%
  group_by(eco_l3_code, eco_l3_name) %>%
  summarise(
    n_lakes         = n(),
    n_tier1_sites   = sum(n_sites_tier1, na.rm = TRUE),
    mean_yrs_tp     = round(mean(max_yrs_tp,     na.rm = TRUE), 1),
    mean_yrs_chla   = round(mean(max_yrs_chla,   na.rm = TRUE), 1),
    mean_yrs_secchi = round(mean(max_yrs_secchi, na.rm = TRUE), 1),
    lakes           = paste(sort(lake_name), collapse = "; "),
    .groups = "drop"
  ) %>%
  arrange(desc(n_lakes))

message("\n=== ECOREGION SUMMARY ===")
print(ecoregion_summary %>%
        select(eco_l3_code, eco_l3_name, n_lakes, n_tier1_sites,
               mean_yrs_tp, mean_yrs_chla, mean_yrs_secchi))

# =============================================================================
# 6. SAVE OUTPUTS
# =============================================================================

write_csv(lake_ecoregion_lookup, file.path(out_dir, "lake_ecoregion_lookup.csv"))
write_csv(ecoregion_summary,     file.path(out_dir, "ecoregion_summary.csv"))
write_csv(stations_eco,          file.path(out_dir, "station_ecoregion_assignments.csv"))

message(sprintf("\nWrote lake_ecoregion_lookup.csv (%d lakes) to %s/",
                nrow(lake_ecoregion_lookup), out_dir))
message("Ecoregion assignment complete.")
