# Generate Synthetic Background Data via Smoothed Bootstrap

`make_smoothed()` resamples observed feature vectors and adds kernel
noise to numeric variables while keeping non-numeric (categorical)
variables unchanged. By choosing bandwidths aimed at 1D or 2D density
estimation, it produces a single multivariate dataset with consistent
low-dimensional marginal distributions.

## Usage

``` r
make_smoothed(
  data,
  n = nrow(data),
  weights = NULL,
  bw = "nrd0",
  adjust = 1,
  shrink = TRUE,
  kernel = c("gaussian", "epanechnikov"),
  seed = NULL
)
```

## Arguments

- data:

  a `data.frame` or numeric `matrix` containing the observed data.

- n:

  a positive integer specifying the number of synthetic observations to
  generate. Defaults to `nrow(data)`.

- weights:

  an optional numeric vector of non-negative observation weights of
  length `nrow(data)`.

- bw:

  bandwidth specification for numeric columns. Either a character rule
  (`"nrd0"`, `"nrd"`, `"SJ"`, `"scott2d"`, `"silverman2d"`), a single
  numeric scalar applied to all numeric columns, or a numeric vector
  matching the number of numeric columns.

- adjust:

  a positive numeric multiplier applied to the selected bandwidth.
  Defaults to `1`.

- shrink:

  logical; if `TRUE` (default), applies variance-preserving shrinkage to
  each perturbed numeric column.

- kernel:

  smoothing kernel family: `"gaussian"` (default) or `"epanechnikov"`.

- seed:

  optional integer seed for reproducibility.

## Value

`make_smoothed()` returns an object of the same class as `data`
(`data.frame` or `matrix`) with `n` rows and the same column names and
factor levels.

## Details

Given `n` resampled row indices \\I_1, \dots, I_n\\ drawn with
replacement from `1:nrow(data)`, each numeric column \\x\\ is perturbed
as \$\$x^\*\_k = x\_{I_k} + \varepsilon_k,\$\$ where \\\varepsilon_k\\
is zero-mean kernel noise with standard deviation equal to the selected
bandwidth \\h\\. When `shrink = TRUE`, variance- preserving shrinkage
(Silverman, 1986; Jones, 1991) is applied: \$\$x^\*\_k = \bar{x} +
\frac{x\_{I_k} - \bar{x} + \varepsilon_k}{\sqrt{1 + h^2 / s_x^2}},\$\$
which preserves the sample mean and variance of each numeric variable.

## See also

[`make_background()`](https://ryo-asashi.github.io/haikei/reference/make_background.md)

## Examples

``` r
synth <- make_smoothed(iris[, 1:4], n = 200, bw = "scott2d", seed = 42)
head(synth)
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width
#> 1     5.494720    3.406480     1.634982  0.02009706
#> 2     5.648081    2.841038     3.211872  1.00113590
#> 3     6.373941    2.881814     4.403634  1.29908391
#> 4     6.553504    3.287223     4.609159  2.67848901
#> 5     5.895820    2.836614     4.695116  1.63994074
#> 6     4.769781    3.861865     1.032226  0.22538929
```
