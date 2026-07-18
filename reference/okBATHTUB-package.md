# okBATHTUB: Empirical Reservoir Eutrophication Modelling

okBATHTUB implements steady-state empirical reservoir water quality
modelling. The package provides three families of phosphorus retention
models, all of which feed into Carlson (1977) Trophic State Index
predictions:

- `"walker"` (default):

  Walker (1985, 1996) BATHTUB Model 1 second-order available-phosphorus
  sedimentation. This is the canonical default in the BATHTUB program
  and is calibrated to U.S. Army Corps of Engineers reservoir data.

- `"vollenweider"`:

  Vollenweider (1976) / Larsen-Mercier (1976) hydraulic-residence
  retention, \\C\_{lake} = C\_{in}/(1 + \sqrt{\tau})\\. Equivalent to
  Walker BATHTUB Model 5 (Northern Lakes). Simpler and requires only
  hydraulic residence time; recommended when ortho-P / total-P
  partitioning is unknown.

- `"oklahoma"`:

  Uses Walker Model 1 for nutrient retention combined with
  Oklahoma-specific chlorophyll-a and Secchi depth regression
  coefficients calibrated from publicly available state lake monitoring
  data.

Users may also pass a fully custom named list of coefficients.

## Important note on retention model fidelity

Earlier versions of okBATHTUB (v0.1.0) used the Vollenweider /
Larsen-Mercier form as the default and labelled it as the "Walker
BATHTUB default." This was incorrect: Walker's BATHTUB documentation
identifies the second-order available-P model (Model 1 in his Table 2)
as the calibrated default, with the Vollenweider / Larsen-Mercier form
available as an alternative (Model 5, "Northern Lakes," explicitly
flagged as not calibrated to CE reservoir data). Starting in v0.1.1,
`coefficients = "walker"` correctly invokes Model 1, and the previous
behaviour is available via `coefficients = "vollenweider"`.

## Core pipeline

The standard single-segment workflow is:


    ok_load() |> ok_hydraulics() |> ok_retention() |> ok_inlake() |> ok_tsi()

For multi-segment reservoirs, pass the result of one segment's
[`ok_inlake()`](https://0011235813.github.io/Oklahoma-BATHTUB/reference/ok_inlake.md)
into the next via
[`ok_segment()`](https://0011235813.github.io/Oklahoma-BATHTUB/reference/ok_segment.md).

## References

Carlson, R.E. (1977). A trophic state index for lakes. Limnology and
Oceanography, 22(2), 361-369.

Larsen, D.P. and Mercier, H.T. (1976). Phosphorus retention capacity of
lakes. Journal of the Fisheries Research Board of Canada, 33(8),
1742-1750.

Vollenweider, R.A. (1976). Advances in defining critical loading levels
for phosphorus in lake eutrophication. Memorie dell'Istituto Italiano di
Idrobiologia, 33, 53-83.

Walker, W.W. (1985). Empirical methods for predicting eutrophication in
impoundments; Report 3, Phase III: Model refinements. Technical Report
E-81-9, U.S. Army Engineer Waterways Experiment Station.

Walker, W.W. (1996). Simplified Procedures for Eutrophication Assessment
and Prediction: User Manual. Instruction Report W-96-2, U.S. Army
Engineer Waterways Experiment Station.

## See also

Useful links:

- <https://0011235813.github.io/Oklahoma-BATHTUB/>

- <https://github.com/0011235813/Oklahoma-BATHTUB>

- Report bugs at <https://github.com/0011235813/Oklahoma-BATHTUB/issues>

## Author

**Maintainer**: Jordon Henderson <jordon.henderson@owrb.ok.gov>
\[copyright holder\]

Authors:

- Jordon Henderson <jordon.henderson@owrb.ok.gov> \[copyright holder\]
