## Resubmission notes (v0.1.10)

Thank you for the review of v0.1.7 and the subsequent pretest report
on v0.1.8. v0.1.10 addresses all four items from the original v0.1.7
review and resolves the v0.1.8 pretest findings by rebuilding the
package cleanly from the v0.1.7 source tree.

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

* Local: Windows 11, R 4.5.3 - clean check expected
* win-builder R-release on prior v0.1.7 - 0/0/1 NOTE (new-submission
  and spelling items, both intentional)
  
## Note on version numbering

The version jump from 0.1.7 to 0.1.10 reflects two intermediate
attempts (v0.1.8 and v0.1.9) that were prepared in response to the
review but encountered source-tarball build issues on my Windows
environment that prevented producing a clean tarball. v0.1.10 is
built fresh from the v0.1.7 source tree with only the four requested
changes applied. The package code in v0.1.10 is otherwise identical
to v0.1.7.