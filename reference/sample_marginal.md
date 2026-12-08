# Generate Synthetic Background Data via Marginal Resampling

`sample_marginal()` resamples each column independently from the
observed data, preserving exact univariate marginal distributions while
removing all cross-variable dependence. It serves as an independence
(product-of-marginals) baseline for benchmarking low-dimensional
marginal estimators.

## Usage

``` r
sample_marginal(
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

`sample_marginal()` returns an object of the same class as `data`
(`data.frame` or `matrix`) with `n` rows and the same column names and
factor levels.

## Examples

``` r
haikei <- sample_marginal(iris, n = 300)
head(haikei)
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1          6.3         2.3          5.8         0.4 versicolor
#> 2          5.5         2.8          5.0         2.1  virginica
#> 3          5.4         2.8          5.5         0.1     setosa
#> 4          5.3         3.4          4.8         1.8     setosa
#> 5          5.5         4.2          1.4         1.3 versicolor
#> 6          6.9         2.5          1.5         1.3     setosa
```
