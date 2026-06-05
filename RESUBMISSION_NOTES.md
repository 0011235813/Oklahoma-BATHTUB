# okBATHTUB v0.1.11 — Resubmission Notes

Submission is **paused** to respect CRAN's submission-cadence guideline
(v0.1.10 was accepted 2026-05-23). The v0.1.11 work is complete and
verified; resume per the checklist below in late June 2026.

## Branch

`wip/v0.1.11-ecoregion-recalibration` (pushed to
`origin` / GitHub `0011235813/Oklahoma-BATHTUB`)

## Commits

- `07a1c5b` — ecoregion correction + recalibration
- `30b15f4` — cleanup + check (tests, docs, archive, regen)

## Status

- v0.1.11 cleanup complete.
- `devtools::check()` clean: 0 errors, 0 warnings, 1 benign NOTE
  ("unable to verify current time" — environmental, not content-related).
- Local install validated end-to-end against the Tom Steed and Crowder
  case studies; predictions match the approved values
  (Tom Steed: TP 69.9, Chl-a 29.3, Secchi 0.64;
  Crowder Scenario D: TP 133.8, Chl-a 54.6, Secchi 0.45).

## Earliest reasonable CRAN resubmission

**June 23, 2026** (30 days after v0.1.10 acceptance on 2026-05-23).

## When ready to resubmit

1. Finalize `okBATHTUB/cran-comments.md` (v0.1.11 draft is in the
   conversation history: maintenance release; ecoregion correction +
   recalibration; cadence justification; no reverse dependencies;
   0/0/1 environmental NOTE).
2. Run `pkgbuild::build()` to produce the v0.1.11 tarball.
3. Submit at <https://xmpalantir.wu.ac.at/cransubmit/>.
4. Revise the JOSS `paper.md` after CRAN acceptance.
