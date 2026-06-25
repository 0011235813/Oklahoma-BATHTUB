## Update notes (v0.1.11)

okBATHTUB 0.1.11 is a data-correction update to version 0.1.10, which
was accepted on 2026-05-23. It corrects the bundled EPA Level III
ecoregion assignments (now derived by spatial join against the
authoritative EPA Level III polygons, using the standard US_L3CODE /
US_L3NAME vocabulary) and recalibrates the Oklahoma coefficient sets
accordingly. Predictions made with `coefficients = "oklahoma"` change
for many lakes as a result. See NEWS.md for full details. There are no
changes to the exported function API or to package dependencies.

## Test environments

* Local: Windows 11, R version 4.5.3 (2026-03-11 ucrt)
* win-builder R-release: R version 4.6.1 (2026-06-24 ucrt) -- Status: OK
* win-builder R-devel: R Under development (unstable, 2026-06-23 r90186 ucrt) -- Status: OK

## R CMD check results

Local `R CMD check --as-cran`: 0 errors, 0 warnings, 1 NOTE.

The local NOTE is "checking for future file timestamps ... NOTE:
unable to verify current time," an environmental artifact (the local
build machine could not reach the remote time-verification service).
This NOTE does not occur on win-builder; both R-release and R-devel
returned Status: OK (0 errors, 0 warnings, 0 NOTEs).

## Submission cadence

This update is submitted 32 days after the acceptance of v0.1.10
(accepted 2026-05-23). I am mindful of CRAN's preference for spacing
out releases; I am submitting now because v0.1.11 corrects a
systematic error in the bundled ecoregion data that materially changes
model output for many lakes, which I judged better to ship as a
correction than to hold back.

## Reverse dependencies

There are no reverse dependencies.

