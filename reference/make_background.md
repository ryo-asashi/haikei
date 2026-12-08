# Unified Interface for Generating Background Distributions

`make_background()` dispatches to one of the background distribution
generators implemented in `haikei` (`"smoothed"`, `"copula"`, or
`"independent"`).

## Usage

``` r
make_background(
  data,
  n = nrow(data),
  method = c("smoothed", "copula", "independent"),
  ...
)
```

## Arguments

- data:

  a `data.frame` or numeric `matrix` containing the observed data.

- n:

  a positive integer specifying the number of synthetic observations to
  generate. Defaults to `nrow(data)`.

- method:

  a character string specifying the generation method: `"smoothed"`
  ([`make_smoothed()`](https://ryo-asashi.github.io/haikei/reference/make_smoothed.md)),
  `"copula"`
  ([`make_copula()`](https://ryo-asashi.github.io/haikei/reference/make_copula.md)),
  or `"independent"`
  ([`make_independent()`](https://ryo-asashi.github.io/haikei/reference/make_independent.md)).

- ...:

  additional arguments passed to the underlying generator function.

## Value

`make_background()` returns an object of the same class as `data`
(`data.frame` or `matrix`) with `n` rows.

## Examples

``` r
bg1 <- make_background(iris, n = 200, method = "smoothed", seed = 1)
bg2 <- make_background(iris, n = 200, method = "copula", seed = 1)
```
