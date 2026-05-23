## Resubmission notes (v0.1.10)

Thank you for the review of v0.1.7. This resubmission addresses all
four items raised:

### 1. References in DESCRIPTION (added linked DOIs/URLs)

References in the `Description:` field now use the form requested,
with no space after `doi:` or `https:` and angle brackets for
auto-linking:

- Walker (1985) <https://hdl.handle.net/11681/13884>
  (U.S. Army Corps of Engineers, ERDC Knowledge Core)
- Walker (1996) <https://hdl.handle.net/11681/4353>
  (U.S. Army Corps of Engineers, ERDC Knowledge Core; the BATHTUB
  Instruction Report W-96-2)
- Carlson (1977) <doi:10.4319/lo.1977.22.2.0361>

Vollenweider (1976) and Larsen and Mercier (1976) are cited by name
only; both are pre-DOI-era journal references for which a verified
DOI is not readily established. Adding speculative or unverified DOIs
would risk broken links.

### 2. Acronyms expanded in DESCRIPTION

- *SWAT* is now spelled out as "Soil and Water Assessment Tool
  ('SWAT')" with URL <https://swat.tamu.edu>.
- *HAWQS* is now spelled out as "U.S. EPA Hydrologic and Water Quality
  System ('HAWQS')" with URL <https://hawqs.tamu.edu>.

### 3. Added `\value{}` to print and summary methods

`man/print.okBATHTUB.Rd` and `man/summary.okBATHTUB.Rd` now contain
`\value{}` blocks documenting that both methods return the input
`okBATHTUB` object invisibly and describing the structure and purpose
of the side-effect console output.

### 4. Replaced `\dontrun{}` with `\donttest{}`

The four `\dontrun{}` blocks in `R/plot.R` examples
(`ok_plot_response()`, `ok_plot_scenario()`, `ok_plot_segments()`,
`ok_plot_tsi()`) have been replaced with `\donttest{}`. These examples
produce ggplot2 objects and require `ggplot2` (listed in `Suggests`)
to be installed. The `\donttest{}` wrapper is the appropriate choice
per the CRAN cookbook: examples are skipped during automated
`R CMD check --as-cran` runs that omit Suggests packages, but remain
runnable when users call `example()` interactively in an environment
with `ggplot2` available.

### Other items unchanged

The remaining v0.1.7 NOTE items ("New submission" and "Possibly
misspelled words: HAWQS, Mercier, Secchi, Trophic, Vollenweider") are
expected and not actionable on the package side. All flagged words are
intentional scientific terminology (scientist surnames, EPA acronym,
ecology term) and are listed in `inst/WORDLIST`.

## Test environments

* Local: Windows 11, R 4.5.x - clean check (0 errors, 0 warnings)
* win-builder R-release (R 4.6.0) on prior v0.1.7 - 0/0/1 NOTE
  (new-submission and spelling items, both intentional)

## Version history

- v0.1.0 through v0.1.7: package development and pre-submission polish.
- v0.1.10 (this submission): addresses the four items from CRAN's
  review of v0.1.7. (Versions 0.1.8 and 0.1.9 were prepared but were
  not successfully built into clean tarballs and not submitted as-is.)
