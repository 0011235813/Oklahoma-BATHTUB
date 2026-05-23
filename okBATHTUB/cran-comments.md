## Resubmission notes (v0.1.9)

Thank you for the pretest report on v0.1.8. This v0.1.9 resubmission
addresses both items raised:

### 1. NOTE: invalid URL `https://epahawqs.tamu.edu`

CRAN's URL checker could not resolve the `epahawqs.tamu.edu`
subdomain. The canonical project URL cited on the EPA's own HAWQS
landing page (https://www.epa.gov/waterdata/hawqs-hydrologic-and-water-quality-system)
is the bare `hawqs.tamu.edu`. DESCRIPTION has been updated to use
`https://hawqs.tamu.edu`, which resolves cleanly.

### 2. ERROR: vignette installation failure

The v0.1.8 source tarball produced by `devtools::build()` on Windows
unexpectedly included pre-rendered vignette outputs (`.html` and
extracted `.R` files) in `vignettes/`, without the corresponding
`.Rmd` source files. This caused the R-devel installer to fail when
attempting to write vignette outputs to a `doc/` directory it had not
created (the original install log showed
`cannot open file '...00new/okBATHTUB/doc/index.html'`).

v0.1.9 ships a clean source tarball: only `.Rmd` source files in
`vignettes/`, no pre-rendered HTML, no extracted R scripts, no
leftover `build/` cache. The package code is otherwise unchanged from
v0.1.8 and contains all four fixes you requested in the prior review
(linked references in DESCRIPTION, expanded SWAT/HAWQS acronyms,
`\value{}` on print/summary methods, `\dontrun{}` replaced with
`\donttest{}` in plot.R examples).

## Test environments

* Local: Windows 11, R 4.5.3 - 0 errors, 0 warnings, 0 notes
* win-builder R-release (R 4.6.0) on v0.1.4 / v0.1.7 - 0/0/1 NOTE
  (new-submission and spelling items, both intentional)

## R CMD check results

Expected: 0 errors | 0 warnings | 1 NOTE (new submission plus
spelling words noted below).

## Notes for CRAN reviewers

The remaining NOTE items are not actionable on the package side:

1. **"Possibly misspelled words: HAWQS, Hydrologic, Mercier, Secchi,
   Trophic, Vollenweider."** All are intentional and correct:
   - *Vollenweider* (Richard Vollenweider) and *Mercier* (Henri
     Mercier) are scientist surnames cited as primary references for
     lake eutrophication modelling.
   - *Secchi* is from Pietro Angelo Secchi, the 19th-century Italian
     astronomer whose name labels the standard water-clarity
     measurement.
   - *HAWQS* and *Hydrologic* are part of the spelled-out name of the
     U.S. EPA Hydrologic and Water Quality System modelling platform.
   - *Trophic* is a standard ecology term (oligotrophic, eutrophic).
   These words are also listed in `inst/WORDLIST`.

2. **"New submission"**: expected for a first-time package.

## Package overview

okBATHTUB implements empirical reservoir eutrophication modelling
using Walker's BATHTUB Model 1 (second-order available-phosphorus
sedimentation; Walker 1985, 1996) as the default retention model. The
Vollenweider (1976) / Larsen-Mercier (1976) hydraulic-residence form
is available as an alternative. The package provides three retention
coefficient sets (`"walker"`, `"vollenweider"`, `"oklahoma"`),
documented with primary literature citations. Oklahoma coefficients
are calibrated from publicly available state lake monitoring data;
full calibration provenance is bundled in `data-raw/` (build-ignored).

No external services or APIs are required at install or load time.

## Downstream dependencies

None. This is a new package.

## Version history

- v0.1.0: initial package construction (not submitted).
- v0.1.1 through v0.1.4: internal review fixes and polish.
- v0.1.5 through v0.1.7: addressed URL items from win-builder NOTE.
- v0.1.8: addressed CRAN reviewer's four-item response.
- v0.1.9 (this submission): addressed pretest URL and tarball
  structure findings.
