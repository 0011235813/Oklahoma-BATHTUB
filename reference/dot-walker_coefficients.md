# Walker (1985, 1996) BATHTUB Model 1 coefficient set

Walker's calibrated second-order phosphorus and nitrogen sedimentation
models, fit to U.S. Army Corps of Engineers reservoir data. This is the
default option in the BATHTUB program.

## Usage

``` r
.walker_coefficients()
```

## Value

Named list of coefficients.

## Details

TP sedimentation rate (mg/m3-yr): \$\$W_s = K \cdot A_1 \cdot P^2\$\$
where \\A_1 = 0.17 \cdot Q_s / (Q_s + 13.3)\\ and \\Q_s =
\max(Z/T,\\4)\\ m/yr. The mass balance solution for the mixed-segment
in-lake TP concentration is then: \$\$P = \frac{-1 + \sqrt{1 + 4 K A_1
P_i T}}{2 K A_1 T}\$\$

TN follows the same form with \\B_1 = 0.0045 \cdot Q_s/(Q_s + 7.2)\\.

Chlorophyll-a and Secchi depth use Walker's nationally-derived log-log
regressions.
