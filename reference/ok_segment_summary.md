# Summarise a multi-segment chain as a data frame

Converts the list output of
[`ok_segment_chain()`](https://0011235813.github.io/Oklahoma-BATHTUB/reference/ok_segment_chain.md)
into a tidy data frame with one row per segment, suitable for plotting
or reporting.

## Usage

``` r
ok_segment_summary(chain_result)
```

## Arguments

- chain_result:

  Named list of `okBATHTUB` objects returned by
  [`ok_segment_chain()`](https://0011235813.github.io/Oklahoma-BATHTUB/reference/ok_segment_chain.md).

## Value

A data frame with one row per segment containing key water quality
predictions and TSI values.
