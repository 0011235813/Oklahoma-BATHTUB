# Archived v0.1.10 calibration artifacts

Snapshot of the v0.1.10 calibration state, captured before the v0.1.11
ecoregion-correction recalibration. Kept so the v0.1.10 calibration can be
reconstituted if needed.

| File | What it is |
|------|------------|
| `ok_ecoregion_assignment_v0.1.10.R` | The v0.1.10 **hardcoded** lake→ecoregion lookup script (contains the `lake_eco_raw` tribble with the bespoke non-EPA code/name scheme). |
| `lake_ecoregion_lookup_v0.1.10.csv` | v0.1.10 bundled lake-level lookup (214 lakes). |
| `ok_lake_ecoregions_v0.1.10.rda` | v0.1.10 bundled dataset (`data/ok_lake_ecoregions.rda`). |
| `okBATHTUB-package_v0.1.10.R` | v0.1.10 `R/okBATHTUB-package.R` including `.oklahoma_coefficients()` with the published Cross Timbers / Central Oklahoma-Texas Plains / Ozark Highlands fits and the statewide pooled fallback. |
| `CALIBRATION_README_v0.1.10.md` | v0.1.10 calibration methodology notes. |

v0.1.11 replaces the hardcoded assignment with a spatial join against the
bundled EPA Level III shapefile and re-fits coefficients under the standard
EPA `US_L3CODE`/`US_L3NAME` vocabulary from the static `All_Lake_Data.csv`
export. See the top-level `NEWS.md` and `data-raw/CALIBRATION_README.md`.
