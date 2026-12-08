# Generate Synthetic Background Data via Smoothed Bootstrap

`sample_smoothed()` resamples observed feature vectors and adds kernel
noise to numeric variables while keeping non-numeric (categorical)
variables unchanged. By choosing bandwidths aimed at univariate or
bivariate density estimation, it produces a single multivariate dataset
with consistent low-dimensional marginal distributions.

## Usage

``` r
sample_smoothed(
  data,
  n = nrow(data),
  weights = NULL,
  bw = "nrd0",
  adjust = 1,
  shrink = TRUE,
  kernel = c("gaussian", "epanechnikov"),
  independent = FALSE,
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

  a non-negative numeric multiplier applied to the selected bandwidth.
  Setting `adjust = 0` disables kernel perturbation. Defaults to `1`.

- shrink:

  logical; if `TRUE` (default), applies variance-preserving shrinkage to
  each perturbed numeric column.

- kernel:

  smoothing kernel family: `"gaussian"` (default) or `"epanechnikov"`.

- independent:

  logical; if `FALSE` (default), entire rows are resampled jointly to
  preserve cross-variable dependence. If `TRUE`, each column is
  resampled independently, yielding a product of univariate smoothed
  marginals.

- seed:

  optional integer seed for reproducibility.

## Value

`sample_smoothed()` returns an object of the same class as `data`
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

## Examples

``` r
haikei <- sample_smoothed(iris[, 1:4], n = 300, bw = "scott2d")
head(haikei)
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width
#> 1     5.549970    2.967179     4.484177   1.8674018
#> 2     6.036880    3.287902     3.202892   0.9123608
#> 3     5.503992    2.864331     5.262868   1.8784101
#> 4     5.794232    2.674587     3.308593   2.0541130
#> 5     5.437218    3.008860     5.368709   1.5877151
#> 6     6.860283    3.231727     5.382861   1.6848599
```
