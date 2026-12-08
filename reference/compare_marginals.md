# Compare Low-Dimensional Marginal Distributions

`compare_marginals()` compares two datasets `x` and `y` across
univariate marginals and bivariate joint marginals specified by `terms`,
optionally incorporating observation weights, and returns the results as
a tidy long-format `data.frame`.

## Usage

``` r
compare_marginals(
  x,
  y,
  xweights = NULL,
  yweights = NULL,
  terms = NULL,
  bins = 20L
)
```

## Arguments

- x:

  a `data.frame` or numeric `matrix` with the same columns as `y`.

- y:

  target `data.frame` or numeric `matrix`.

- xweights:

  optional numeric vector of non-negative observation weights for `x` of
  length `nrow(x)`. Defaults to `NULL` (equal weights).

- yweights:

  optional numeric vector of non-negative observation weights for `y` of
  length `nrow(y)`. Defaults to `NULL` (equal weights).

- terms:

  optional specification of univariate and bivariate terms to evaluate:
  a `formula` (e.g., `~ (Sepal.Length + Sepal.Width)^2`), a `terms`
  object, a fitted model object, or a character vector of term labels /
  shorthand (e.g., `c("Sepal.Length", "Sepal.Length:Petal.Length")` or
  `".^2"`). Defaults to `NULL` (all univariate variables and all
  bivariate pairs).

- bins:

  an integer number of quantile bins per numeric axis for computing
  bivariate `"tv"`. Defaults to `20L`.

## Value

`compare_marginals()` returns a `data.frame` with columns:

- term:

  character; univariate variable name or colon-separated pair
  `"var1:var2"` for bivariate terms.

- order:

  integer; `1L` for univariate marginals and `2L` for bivariate pairs.

- metric:

  character; discrepancy metric name (`"ks"`, `"w1"`, `"tv"`, `"mean"`,
  `"sd"`, `"spearman"`, or `"kendall"`).

- value:

  numeric; computed discrepancy value.

## Details

For numeric variables, marginal fidelity is measured via the two-sample
Kolmogorov–Smirnov statistic (`"ks"`), the exact Wasserstein-1 distance
(`"w1"`) between the two (weighted) empirical distributions, and
differences in (weighted) mean (`"mean"`) and standard deviation
(`"sd"`, computed as `x - y`). For categorical variables, fidelity is
measured via the total variation distance (`"tv"`).

For pairs of variables, `compare_marginals()` computes the bivariate
binned total variation distance (`"tv"`) on (weighted) empirical
quantile bins of `y` (for numeric variables) or factor levels (for
categorical variables). For numeric-numeric pairs, it also computes the
absolute differences in (weighted) Spearman rank correlation
(`"spearman"`) and Kendall rank correlation (`"kendall"`, included when
both `xweights` and `yweights` are `NULL`).

## Examples

``` r
haikei <- sample_copula(iris, n = 300, seed = 42)
res <- compare_marginals(haikei, iris)
summary(res)
#>   order   metric  n      mean    median        min       max
#> 1     1       ks  4  0.045000  0.045000  0.0366700  0.053330
#> 2     1     mean  4 -0.027370 -0.028490 -0.0509300 -0.001584
#> 3     1       sd  4  0.002982  0.002222 -0.0009152  0.008401
#> 4     1       tv  1  0.033330  0.033330  0.0333300  0.033330
#> 5     1       w1  4  0.046970  0.049380  0.0295800  0.059550
#> 6     2  kendall  6  0.035700  0.042780  0.0054490  0.061600
#> 7     2 spearman  6  0.040360  0.041450  0.0111900  0.076380
#> 8     2       tv 10  0.269300  0.306700  0.1000000  0.426700

res_sub <- compare_marginals(haikei, iris, terms = ~ (Sepal.Length + Petal.Length)^2)
res_sub
#>                         term order   metric        value
#> 1               Sepal.Length     1       ks  0.050000000
#> 2               Sepal.Length     1       w1  0.058099385
#> 3               Sepal.Length     1     mean -0.050928092
#> 4               Sepal.Length     1       sd  0.002531994
#> 5               Petal.Length     1       ks  0.040000000
#> 6               Petal.Length     1       w1  0.059553612
#> 7               Petal.Length     1     mean -0.018536621
#> 8               Petal.Length     1       sd  0.001911587
#> 9  Sepal.Length:Petal.Length     2       tv  0.380000000
#> 10 Sepal.Length:Petal.Length     2 spearman  0.011186154
#> 11 Sepal.Length:Petal.Length     2  kendall  0.005448740
```
