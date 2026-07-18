# Construct an okBATHTUB result object

Internal constructor for the `okBATHTUB` S3 class. All pipeline
functions return and accept objects of this class, enabling pipe-based
workflows. Users do not call this function directly.

## Usage

``` r
new_okBATHTUB(data, step, meta = list())
```

## Arguments

- data:

  A named list of model state values accumulated across steps.

- step:

  Character string naming the pipeline step that produced this object
  (e.g. `"load"`, `"hydraulics"`, `"retention"`, `"inlake"`, `"tsi"`).

- meta:

  A named list of metadata (segment label, coefficient set, etc.).

## Value

An object of class `okBATHTUB`.
