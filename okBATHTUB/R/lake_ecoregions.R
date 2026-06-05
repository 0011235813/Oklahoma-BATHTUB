#' Oklahoma lakes -> EPA Level III ecoregion lookup
#'
#' @description
#' A data frame mapping 138 Oklahoma lakes to their
#' EPA Level III ecoregion, with monitoring coverage statistics from a
#' 1998-2023 snapshot of publicly available state lake monitoring
#' records. Useful for quickly resolving an ecoregion for use with
#' `coefficients = "oklahoma"`, or for understanding which lakes have
#' sufficient monitoring history to support empirical analysis.
#'
#' @format A data frame with one row per lake and the following columns:
#' \describe{
#'   \item{lake_name}{Character. Lake name as it appeared in source
#'     monitoring records.}
#'   \item{eco_l3_code}{Character. EPA Level III ecoregion numeric code
#'     (as string, `US_L3CODE`), e.g. `"29"` for Cross Timbers.}
#'   \item{eco_l3_name}{Character. EPA Level III ecoregion name
#'     (`US_L3NAME`).}
#'   \item{n_sites_total}{Integer. Total number of monitoring stations
#'     on this lake in the source dataset.}
#'   \item{n_sites_tier1}{Integer. Number of stations with at least
#'     3 years each of TP, chlorophyll-a, and Secchi data (the core
#'     calibration parameters). Always `<= n_sites_total`.}
#'   \item{latitude}{Numeric. Approximate lake centroid latitude
#'     (WGS84 decimal degrees), computed as the mean of monitoring
#'     station coordinates.}
#'   \item{longitude}{Numeric. Approximate lake centroid longitude.}
#'   \item{max_yrs_tp}{Integer. Maximum number of calendar years (in
#'     the 1998-2023 window) with any reported total phosphorus data at
#'     any station on the lake.}
#'   \item{max_yrs_chla}{Integer. Same, for chlorophyll-a.}
#'   \item{max_yrs_secchi}{Integer. Same, for Secchi depth.}
#'   \item{max_yrs_tn}{Integer. Same, for total nitrogen.}
#' }
#'
#' @section Coverage statistics caveats:
#' The `n_sites_*` and `max_yrs_*` columns reflect a 1998-2023 snapshot
#' taken when the calibration was performed. They are **not** updated
#' automatically with new monitoring data. Treat them as a useful
#' starting point for assessing data availability, not as a current
#' inventory. For up-to-date monitoring coverage, query the source
#' monitoring system directly.
#'
#' @section Ecoregion assignment:
#' Ecoregion assignment uses EPA Level III boundaries (Griffith et al.
#' 2004) applied by spatial join of each lake's monitoring-station
#' coordinates against the bundled ecoregion polygons; each lake takes
#' the ecoregion of the majority of its stations, with a
#' nearest-feature fallback for stations just outside a polygon edge.
#' All lakes in the current dataset are assigned an ecoregion. Lakes in
#' ecoregions without an ecoregion-specific coefficient set use the
#' statewide pooled regressions when modelling with
#' `coefficients = "oklahoma"`.
#'
#' @source
#' Compiled from publicly available Oklahoma lake monitoring records
#' (1998-2023). Ecoregion polygons from Griffith, G.E. et al. (2004),
#' *Ecoregions of Oklahoma*, U.S. Geological Survey, Reston, Virginia.
#' See `data-raw/ok_ecoregion_assignment.R` in the package source for
#' the assignment script.
#'
#' @examples
#' # All lakes in a specific ecoregion
#' head(ok_lake_ecoregions[ok_lake_ecoregions$eco_l3_name == "Cross Timbers", ])
#'
#' # Lakes with the longest monitoring history
#' top_monitored <- ok_lake_ecoregions[
#'   order(-ok_lake_ecoregions$max_yrs_tp), ][1:10, ]
#' top_monitored[, c("lake_name", "eco_l3_name", "max_yrs_tp")]
#'
#' @seealso [ok_lake_ecoregion()], [`ok_reservoirs`]
"ok_lake_ecoregions"


#' Look up an Oklahoma lake's EPA Level III ecoregion
#'
#' @description
#' Convenience wrapper around [`ok_lake_ecoregions`] for retrieving the
#' ecoregion assignment for one or more lakes. Always returns a data
#' frame so that the return type is stable across single-match and
#' multi-match results.
#'
#' To get a bare ecoregion name string for use in [ok_load()], use:
#'
#' ```r
#' eco <- ok_lake_ecoregion("Arcadia Lake", exact = TRUE)$eco_l3_name
#' ```
#'
#' @param lake_name Character. One or more lake names to look up.
#'   Partial matching is supported (case-insensitive) unless `exact`
#'   is `TRUE`.
#' @param exact Logical. If `TRUE`, requires an exact name match
#'   (case-insensitive). Default `FALSE`.
#' @param simplify Deprecated. Retained for backward compatibility with
#'   pre-0.1.3 callers; ignored with a deprecation warning. The function
#'   always returns a data frame.
#'
#' @return A data frame of zero or more rows from [`ok_lake_ecoregions`]
#'   with all columns. An unmatched lookup returns an empty data frame
#'   (with the correct column structure) plus a warning.
#'
#' @examples
#' # Standard usage: exact match, extract ecoregion name
#' eco <- ok_lake_ecoregion("Arcadia Lake", exact = TRUE)$eco_l3_name
#' eco
#'
#' # Partial match: returns a data frame of all matches
#' ok_lake_ecoregion("Tenkiller")
#'
#' # Use in pipeline
#' eco <- ok_lake_ecoregion("Arcadia Lake", exact = TRUE)$eco_l3_name
#' if (length(eco) == 1L && !is.na(eco)) {
#'   ok_load(inflow_m3yr   = 45e6,
#'           tp_inflow_ugl = 120,
#'           coefficients  = "oklahoma",
#'           ecoregion     = eco)
#' }
#'
#' @seealso [`ok_lake_ecoregions`], [ok_reservoir()]
#' @export
ok_lake_ecoregion <- function(lake_name,
                              exact    = FALSE,
                              simplify = NULL) {

  if (!is.null(simplify)) {
    warning(
      "The 'simplify' argument to ok_lake_ecoregion() is deprecated as of ",
      "v0.1.3 and is ignored. The function now always returns a data frame ",
      "for type stability. Use `$eco_l3_name` to extract the ecoregion name.",
      call. = FALSE
    )
  }

  if (!is.character(lake_name) || length(lake_name) < 1L)
    stop("'lake_name' must be a non-empty character vector.", call. = FALSE)

  df <- get("ok_lake_ecoregions", envir = asNamespace("okBATHTUB"))

  if (exact) {
    matched <- tolower(df$lake_name) %in% tolower(lake_name)
  } else {
    escape_regex <- function(s) gsub("([][\\.|()^$*+?{}\\\\])", "\\\\\\1", s)
    pattern <- paste(vapply(lake_name, escape_regex, character(1)),
                     collapse = "|")
    matched <- grepl(pattern, df$lake_name, ignore.case = TRUE)
  }

  result <- df[matched, , drop = FALSE]
  rownames(result) <- NULL

  if (nrow(result) == 0L) {
    warning(
      sprintf("No lakes matched %s in ok_lake_ecoregions.",
              paste0("'", paste(lake_name, collapse = "', '"), "'")),
      call. = FALSE
    )
  } else if (nrow(result) > 1L && length(lake_name) == 1L && !exact) {
    message(sprintf(
      "ok_lake_ecoregion(): %d lakes matched '%s'. Returning all matches.",
      nrow(result), lake_name
    ))
  }

  result
}
