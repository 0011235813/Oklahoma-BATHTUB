---
title: 'okBATHTUB: Empirical Reservoir Eutrophication Modelling in R with Oklahoma Calibration'
tags:
  - R
  - water quality
  - eutrophication
  - reservoir
  - BATHTUB
  - phosphorus
  - chlorophyll-a
  - trophic state
  - Oklahoma
authors:
  - name: Jordon Henderson
    orcid: 0009-0009-1546-9673
    affiliation: 1
affiliations:
  - name: Independent researcher, Oklahoma, USA
    index: 1
date: 23 May 2026
bibliography: paper.bib
---

# Summary

`okBATHTUB` is an R package implementing the steady-state empirical
reservoir eutrophication modelling framework of @walker1985 and
@walker1996, commonly known as the BATHTUB model. The package predicts
in-lake total phosphorus, total nitrogen, chlorophyll-a, and Secchi
depth from tributary nutrient and hydraulic loading inputs, and
computes Carlson Trophic State Indices [@carlson1977]. The package
ships with optional Oklahoma-specific chlorophyll-a and Secchi
regression coefficients calibrated from 25 years of publicly available
state lake monitoring data spanning 82 reservoirs across seven EPA
Level III ecoregions, but is fully usable for reservoirs anywhere.

The package implements three retention model families: the canonical
Walker BATHTUB Model 1 (second-order available-phosphorus
sedimentation), the equivalent Vollenweider [@vollenweider1976] /
Larsen-Mercier [@larsen1976] hydraulic-residence formulation, and a
Walker Model 1 variant using Oklahoma ecoregion-specific chlorophyll-a
and Secchi coefficients. The pipeline interface composes naturally
with the native R pipe (`|>`), supports single-segment and
multi-segment reservoir configurations, and includes load-reduction
scenario analysis for nutrient management applications. Visualization
functions built on `ggplot2` produce publication-ready load-response
curves, scenario sweeps, multi-segment longitudinal plots, and Carlson
TSI deviation diagrams.

# Statement of need

The original BATHTUB software [@walker1996] is distributed by the
U.S. Army Corps of Engineers as a closed-source Windows executable
with a fixed user interface. While it remains a canonical tool in
reservoir water quality management, the closed-source distribution
makes it difficult to embed in modern reproducible workflows, to call
programmatically from watershed loading models, or to extend with
region-specific calibrations. There is no openly licensed BATHTUB
implementation on CRAN, and existing R-based eutrophication tooling
focuses primarily on lakes rather than reservoirs.

State environmental agencies routinely face a two-model nutrient
management problem: a watershed loading model (typically the Soil and
Water Assessment Tool, SWAT [@arnold2012], or the EPA Hydrologic and
Water Quality System, HAWQS [@yen2016]) produces tributary nutrient
loads, and a receiving-water model translates those loads into
predicted in-lake water quality endpoints. `okBATHTUB` is designed to
fill this second role within scripted, reproducible R workflows. The
package allows users to feed HAWQS or SWAT output directly into the
BATHTUB framework, run load-reduction scenarios programmatically, and
generate publication-ready figures without leaving R.

The same scripted, reproducible interface serves academic researchers
working on reservoir eutrophication. The closed-source distribution
of the original BATHTUB software has historically limited its use in
comparative studies, sensitivity analyses, and methods development
that require programmatic access to the underlying calculations.
`okBATHTUB` exposes each step of the BATHTUB pipeline as a separate
R function, making the framework directly usable for hypothesis
testing, coefficient calibration to new regions or systems, and
integration with other R-based water quality and limnology tooling.

The bundled Oklahoma calibration addresses a regional gap. The
Walker (1985) national chlorophyll-a and Secchi regressions were
calibrated on a heterogeneous national reservoir dataset and exhibit
substantial residual scatter when applied to Oklahoma reservoirs in
the south-central United States. The Oklahoma coefficients shipped
in `okBATHTUB` are calibrated separately within each EPA Level III
ecoregion that contains a meaningful number of monitored Oklahoma
lakes, producing locally appropriate predictions for users in this
region. Users elsewhere can supply their own calibration coefficients
through the same coefficient interface.

# Functionality

The core modelling pipeline consists of five composable functions:

- `ok_load()` assembles tributary nutrient and hydraulic load inputs
- `ok_hydraulics()` adds reservoir morphometry and computes hydraulic
  residence time
- `ok_retention()` applies the chosen retention model
- `ok_inlake()` computes mass-balance in-lake nutrient concentrations
  and applies the chlorophyll-a and Secchi regressions
- `ok_tsi()` computes Carlson Trophic State Indices

Multi-segment reservoirs are handled by `ok_segment()` and
`ok_segment_chain()`. Load-reduction scenarios are handled by
`ok_scenario()` and `ok_scenario_sweep()`. Lookup functions
`ok_reservoir()` and `ok_lake_ecoregion()` provide convenient access
to bundled Oklahoma reservoir morphometry and ecoregion assignments.
Visualization is provided by `ok_plot_response()`,
`ok_plot_scenario()`, `ok_plot_segments()`, and `ok_plot_tsi()`.

The package is documented with three vignettes covering general use,
the Oklahoma-specific workflow, and integration with HAWQS output. The
test suite covers the retention models, the chlorophyll-a and Secchi
regressions, the multi-segment pipeline, the scenario tools, and the
bundled datasets.

# Acknowledgements

`okBATHTUB` was developed independently on personal time and personal
equipment. The author thanks the Oklahoma Water Resources Board for
making the Lakes Monitoring Program (LMP) data publicly available,
which made the regional calibration possible. The package is not a
product of, sponsored by, or affiliated with any employer or
government agency.

# References
