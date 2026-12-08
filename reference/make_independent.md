# Generate Synthetic Data by Independent Column-Wise Resampling

`make_independent()` resamples each column independently from the
observed data, preserving exact 1D univariate marginal distributions
while removing all cross-variable dependence. It serves as an
independence (product-of-marginals) baseline for benchmarking
low-dimensional marginal estimators.

## Usage

``` r
make_independent(
  data,
  n = nrow(data),
  weights = NULL,
  replace = TRUE,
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

- replace:

  logical; should sampling be with replacement? Defaults to `TRUE`. If
  `FALSE`, `n` cannot exceed `nrow(data)`.

- seed:

  optional integer seed for reproducibility.

## Value

`make_independent()` returns an object of the same class as `data`
(`data.frame` or `matrix`) with `n` rows and the same column names and
factor levels.

## See also

[`make_background()`](https://ryo-asashi.github.io/haikei/reference/make_background.md)

## Examples

``` r
indep <- make_independent(iris, n = 150, seed = 42)
head(indep)
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1          5.3         3.4          4.1         1.3 versicolor
#> 2          5.6         3.2          1.4         2.2  virginica
#> 3          6.1         2.8          5.6         0.4  virginica
#> 4          6.7         2.9          4.3         0.2  virginica
#> 5          5.6         3.3          5.1         2.0 versicolor
#> 6          5.3         3.0          1.6         0.2     setosa
```
