# Vollenweider (1976) / Larsen-Mercier (1976) coefficient set

First-order hydraulic-residence retention model: \$\$R\_{TP} =
\frac{1}{1 + 1/\sqrt{\tau}}\$\$ equivalently \\C\_{lake} = C\_{in} /
(1 + \sqrt{\tau})\\.

## Usage

``` r
.vollenweider_coefficients()
```

## Value

Named list of coefficients.

## Details

This is mathematically equivalent to Walker (1996) BATHTUB Model 5
(Northern Lakes), which Walker explicitly notes is **not** calibrated to
Corps of Engineers reservoir data and "likely to require calibration to
site-specific data." It is offered here for users who want a
parsimonious single-parameter retention model, particularly when ortho-P
/ total-P partitioning information is unavailable.
