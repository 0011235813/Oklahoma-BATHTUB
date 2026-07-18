# Resolve coefficient set from argument

Returns the appropriate named coefficient list given a `coefficients`
argument. Accepts `"walker"` (Walker BATHTUB Model 1, default),
`"vollenweider"` (Vollenweider/Larsen-Mercier, equivalent to Walker
Model 5), `"oklahoma"` (Walker Model 1 retention plus Oklahoma-specific
chlorophyll/Secchi regressions), or a user-supplied named list.

## Usage

``` r
.resolve_coefficients(coefficients, ecoregion = NULL)
```

## Arguments

- coefficients:

  One of `"walker"`, `"vollenweider"`, `"oklahoma"`, or a named list of
  custom coefficients.

- ecoregion:

  EPA Level III ecoregion name. Used only with
  `coefficients = "oklahoma"`.

## Value

A named list of coefficients.
