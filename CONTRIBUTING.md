# Contributing to okBATHTUB

okBATHTUB is maintained by one person. Bug reports, questions, and focused
contributions are welcome, and the notes below keep them easy to handle.

## Reporting bugs

Open an issue at https://github.com/0011235813/Oklahoma-BATHTUB/issues with:

- the okBATHTUB version (`packageVersion("okBATHTUB")`) and your R version
- a minimal reproducible example, including the inputs you passed
- what you expected and what you got

## Questions and support

Use GitHub issues for questions about usage or interpretation of results.
Support is best effort and handled by the maintainer. Please check the
vignettes and the documentation site first:
https://0011235813.github.io/Oklahoma-BATHTUB/

## Proposing changes

1. Open an issue describing the change before you write code, especially for
   anything that touches model structure or calibration.
2. Fork the repository and make one focused change per pull request.
3. Add or update tests in `okBATHTUB/tests/testthat/`.
4. Update `okBATHTUB/NEWS.md` and regenerate documentation with
   `devtools::document()`.
5. Confirm `devtools::test()` and `devtools::check()` pass on the
   `okBATHTUB/` package folder.

The R package lives in the `okBATHTUB/` subdirectory, not at the repository
root.

## Calibration data and model changes

Changes to coefficients must be reproducible from the scripts in
`okBATHTUB/data-raw/` and documented in
`okBATHTUB/data-raw/CALIBRATION_README.md`. Additional Oklahoma lake
monitoring data that could extend the calibration is welcome. Open an issue
describing the source, years covered, and parameters before submitting it.

## Governance

The maintainer makes final decisions on model structure, calibration, and
releases. Releases to CRAN follow CRAN's submission guidelines, so a merged
change may not reach CRAN right away. All participants are expected to follow
the [Code of Conduct](CODE_OF_CONDUCT.md).
