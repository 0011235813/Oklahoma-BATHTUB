# okBATHTUB Oklahoma Calibration — Methodology Notes

**Data preparation:** `ok_lake_data_prep.R`
**Calibration script:** `ok_recalibration.R`
**Ecoregion assignment:** `ok_ecoregion_assignment.R`
**Source of truth for coefficient values:** `ok_calibration_coefficients_v0111.csv`

---

## Overview

okBATHTUB's `"oklahoma"` coefficient set uses empirical regression
coefficients to predict in-lake chlorophyll-a from total phosphorus
(TP) and Secchi depth from chlorophyll-a. These relationships are
fitted from publicly available Oklahoma lake monitoring data and are
applied per EPA Level III ecoregion. TP and TN retention use Walker
BATHTUB Model 1 (second-order available-P sedimentation) throughout;
retention calibration would require paired tributary inflow load data
and is out of scope for the empirical Chl-a / Secchi regressions
documented here.

> **v0.1.11 correction.** Releases through v0.1.10 assigned lakes to
> ecoregions using a hardcoded table with a non-standard code/name
> scheme (e.g. code 27 labelled "Central Oklahoma/Texas Plains", which
> is not an EPA Level III ecoregion). v0.1.11 assigns ecoregions by
> spatial join against the bundled EPA Level III polygons
> (`inst/extdata/ok_eco_l3/`) and adopts the standard `US_L3CODE` /
> `US_L3NAME` vocabulary. The coefficients below were re-fitted under
> the corrected assignments. This release also resolves the
> lookup-vs-fit provenance discrepancy noted in v0.1.2 of this document.

---

## Regression equations

**Chlorophyll-a from in-lake TP (log-log OLS):**

    log10(Chl-a) = a + b * log10(TP)

**Secchi depth from chlorophyll-a (log-log OLS):**

    log10(Secchi) = a + b * log10(Chl-a)

Walker (1985, 1996) national reference values for comparison:
- Chl-a: a = -1.136, b = 1.449
- Secchi: a = 0.616, b = -0.473

---

## Calibration data

- **Source:** Publicly available Oklahoma lake monitoring data
  (Beneficial Use Monitoring Program / Lake Monitoring Program records),
  provided as a static export (`All_Lake_Data.csv`). As of v0.1.11 the
  calibration is reproducible from this static export rather than a live
  database pull; see **Recalibration** below.
- **Period:** 1998-2023
- **Aggregation unit:** lake-station-year (each row is the arithmetic
  mean of growing-season surface grab samples at one monitoring station
  for one calendar year)
- **Season:** Growing season (May-October)
- **Minimum samples per lake-station-year:** 3 per parameter
- **Joint filter:** Records must have valid TP, chlorophyll-a, AND
  Secchi values to be included in either regression. Consequently the
  per-ecoregion sample sizes are identical across the Chl-a and Secchi
  fits.
- **Chlorophyll:** Pheophytin-corrected.
- **Calibration set after filtering:** 186 lake-station-years across
  48 lakes.
- **Ecoregion assignment:** EPA Level III (Griffith et al. 2004), by
  spatial join (`ok_ecoregion_assignment.R`).

---

## Coefficient cascade logic

For each ecoregion and each regression, coefficients are selected using
the following cascade:

1. **Oklahoma ecoregion-specific fit** — used when ALL of:
   - n_obs >= 15 AND
   - n_lakes >= 5 AND
   - R^2 >= 0.25

2. **Oklahoma statewide pooled fit** (`oklahoma_pooled`) — used when the
   ecoregion-specific fit does not meet all three criteria above.

3. **Walker (1985) defaults** — used only if the statewide pooled fit
   also fails (not triggered in the current calibration).

Under the corrected ecoregion assignments and the reproducible static
export, only **Cross Timbers** and **Central Great Plains** have enough
complete-data lakes to clear the thresholds. All other ecoregions fall
back to the statewide pooled fit, most because they have fewer than 5
complete-data (TP + Chl-a + Secchi) lakes:

| Ecoregion | Complete-data lakes | Outcome |
|---|---|---|
| Cross Timbers | 20 | ecoregion-specific |
| Central Great Plains | 13 | ecoregion-specific |
| Arkansas Valley | 4 | pooled (< 5 lakes) |
| Ouachita Mountains | 4 | pooled (< 5 lakes) |
| Ozark Highlands | 4 | pooled (< 5 lakes) |
| Flint Hills | 2 | pooled (< 5 lakes) |
| Central Irregular Plains | 1 | pooled (< 5 lakes) |
| All others | 0 | pooled (no in-state complete-data lakes) |

---

## R^2 minimum threshold — scientific justification

A minimum R^2 of 0.25 is applied to ecoregion-specific fits: an
ecoregion-specific regression must demonstrate meaningful predictive
power to be preferred over the statewide pooled model. An R^2 below 0.25
indicates that less than 25% of the chlorophyll-a or Secchi variance is
explained by the predictor. In the current calibration both qualifying
ecoregions (Cross Timbers, Central Great Plains) clear this threshold;
the remaining ecoregions fall back to pooled on sample-size grounds
(< 5 complete-data lakes and/or < 15 observations) before R^2 is even
reached.

**Turbidity context (Arkansas Valley).** Oklahoma's Arkansas Valley
reservoirs (Eufaula, Robert S. Kerr, Webbers Falls, Wister) are among
the most turbid in the state. In flood-dominated, turbid Plains
reservoirs the TP -> Chl-a relationship is suppressed by light
limitation from inorganic suspended sediment (non-algal turbidity);
Jones & Knowlton (2005) and Dzialowski et al. (2011) document that when
non-algal turbidity is high, algal biomass per unit phosphorus
collapses because light, not nutrients, controls primary production.
The pooled coefficients applied to these reservoirs do not capture this
suppression, so chlorophyll-a predictions for highly turbid Arkansas
Valley reservoirs should be interpreted with caution.

---

## Final coefficient table

Source of truth: `ok_calibration_coefficients_v0111.csv`. Values below
are rounded to 4 decimal places (the reportable precision used in
`.oklahoma_coefficients()`).

| Ecoregion | Chl-a a | Chl-a b | Chl-a source | Chl-a R^2 | Chl-a n / lakes |
|---|---|---|---|---|---|
| Cross Timbers | 0.2462 | 0.6436 | oklahoma_ecoregion | 0.383 | 136 / 20 |
| Central Great Plains | -0.3032 | 0.9597 | oklahoma_ecoregion | 0.682 | 26 / 13 |
| All other ecoregions | 0.2987 | 0.5929 | oklahoma_pooled | 0.295 | 186 / 48 |

| Ecoregion | Secchi a | Secchi b | Secchi source | Secchi R^2 | Secchi n / lakes |
|---|---|---|---|---|---|
| Cross Timbers | 0.4612 | -0.5649 | oklahoma_ecoregion | 0.324 | 136 / 20 |
| Central Great Plains | 0.6147 | -0.5532 | oklahoma_ecoregion | 0.566 | 26 / 13 |
| All other ecoregions | 0.3908 | -0.4917 | oklahoma_pooled | 0.274 | 186 / 48 |

"All other ecoregions" covers every EPA Level III ecoregion in Oklahoma
other than Cross Timbers and Central Great Plains (Arkansas Valley,
Ouachita Mountains, Ozark Highlands, Flint Hills, Central Irregular
Plains, Boston Mountains, Southwestern Tablelands, South Central Plains,
High Plains, East Central Texas Plains), all of which use the statewide
pooled fit. The pooled fit (n = 186, lakes = 48) includes records from
all ecoregions.

---

## Comparison to Walker (1985, 1996)

Oklahoma Chl-a slopes (0.59-0.96) are shallower than Walker's national
slope of 1.449 (with the exception of Central Great Plains, which
approaches but does not reach it). This is ecologically expected:
Walker's dataset includes many clear glacial lakes where TP -> Chl-a is
tightly coupled, whereas Oklahoma's warm, often turbid reservoirs show
a more muted algal response per unit phosphorus.

---

## Known limitations

1. **Retention uses Walker defaults.** Retention calibration would
   require paired tributary grab samples and USGS daily discharge data
   to compute annual TP loads. Out of scope for this empirical Chl-a /
   Secchi calibration.

2. **Reduced data depth.** The reproducible static export (1998-2023)
   carries somewhat fewer years-of-record per lake than the live
   database pull used through v0.1.10, yielding 186 lake-station-years
   across 48 lakes. The trade-off buys full reproducibility from the
   `data-raw/` scripts.

3. **Sparse ecoregions.** Several ecoregions (Arkansas Valley, Ouachita
   Mountains, Ozark Highlands, Flint Hills, and others) have fewer than
   5 complete-data lakes and therefore use the statewide pooled fit.
   More monitoring data would strengthen these ecoregions in future
   recalibrations.

4. **Arkansas Valley turbidity.** See the turbidity context above; the
   pooled coefficients do not account for non-algal turbidity in the
   most turbid Arkansas Valley reservoirs.

5. **Temporal scope.** Calibration covers 1998-2023, which includes the
   2011-2013 drought; a wet/dry sensitivity analysis is recommended for
   future work.

---

## Recalibration

To recalibrate with updated data:

1. Point `OKBATHTUB_LAKE_DATA` at the lake-monitoring export (long
   format, one row per measurement), or place it at the default path
   used by `ok_lake_data_prep.R`.
2. From the package root, run, in order:
   - `source("data-raw/ok_ecoregion_assignment.R")` — rebuilds
     `lake_ecoregion_lookup.csv` by spatial join.
   - `source("data-raw/ok_recalibration.R")` — sources
     `ok_lake_data_prep.R` to build `all_lakes`, joins the ecoregion
     lookup, fits the cascade, and writes
     `ok_calibration_coefficients_v0111.csv`.
3. Transcribe the resulting coefficient values into
   `.oklahoma_coefficients()` in `R/okBATHTUB-package.R` (4 dp), and
   update `tests/testthat/test-calibration-metadata.R`.

This package does not bundle a data-pull connector. Users with access
to AWQMS, BUMP, or other lake monitoring data sources should use their
preferred database tooling to produce the long-format export.

---

## References

- Walker, W.W. (1985). Empirical methods for predicting eutrophication
  in impoundments; Report 3, Phase III: Model refinements. Technical
  Report E-81-9, U.S. Army Engineer Waterways Experiment Station.
- Walker, W.W. (1996). Simplified Procedures for Eutrophication
  Assessment and Prediction: User Manual. U.S. Army Corps of Engineers,
  Instruction Report W-96-2.
- Jones, J.R. and Knowlton, M.F. (2005). Chlorophyll response to
  nutrients and non-algal seston in Missouri reservoirs and oxbow lakes.
  Lake and Reservoir Management 21(3): 361-371.
- Dzialowski, A.R. et al. (2011). Effects of non-algal turbidity on
  cyanobacterial biomass in seven turbid Kansas reservoirs. Lake and
  Reservoir Management 27(1): 6-14.
- Jones, J.R. and Hubbart, J.A. (2011). Empirical estimation of
  non-chlorophyll light attenuation in Missouri reservoirs. Lake and
  Reservoir Management 27(2): 103-107.
- Griffith, G.E. et al. (2004). Ecoregions of Oklahoma. U.S. Geological
  Survey, Reston, Virginia.
