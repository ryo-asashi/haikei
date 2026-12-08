# Interpolate Empirical Quantiles

Evaluates the empirical quantile function at probability vector `probs`
given a pre-sorted numeric vector `x`.

## Usage

``` r
quantile_interp_cpp(x, probs, type = 7L)
```

## Arguments

- x:

  a numeric vector sorted in ascending order.

- probs:

  a numeric vector of probabilities in `[0, 1]`.

- type:

  an integer specifying the quantile type: `7` (default R linear
  interpolation) or `4` (linear interpolation of the empirical CDF).

## Value

Numeric vector of interpolated quantiles.
