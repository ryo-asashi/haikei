# Evaluate 1D and 2D Marginal Fidelity

`eval_marginals()` compares a synthetic background dataset `x` against
the target dataset `y` across 1D univariate marginals and 2D bivariate
pairs specified by `terms`, optionally incorporating observation
weights.

## Usage

``` r
eval_marginals(
  x,
  y,
  weights.x = NULL,
  weights.y = NULL,
  terms = NULL,
  bins = 20L
)
```

## Arguments

- x:

  a `data.frame` or numeric `matrix` with the same columns as `y`.

- y:

  target `data.frame` or numeric `matrix`.

- weights.x:

  optional numeric vector of non-negative observation weights for `x` of
  length `nrow(x)`. Defaults to `NULL` (equal weights).

- weights.y:

  optional numeric vector of non-negative observation weights for `y` of
  length `nrow(y)`. Defaults to `NULL` (equal weights).

- terms:

  optional specification of 1D and 2D terms to evaluate: a `formula`
  (e.g., `~ (Sepal.Length + Sepal.Width)^2`), a `terms` object, a fitted
  model object, or a character vector of term labels / shorthand (e.g.,
  `c("Sepal.Length", "Sepal.Length:Petal.Length")` or `".^2"`). Defaults
  to `NULL` (all 1D variables and all 2D pairs).

- bins:

  an integer number of quantile bins per numeric axis for computing
  `tv_2d`. Defaults to `20L`.

## Value

`eval_marginals()` returns a list with three elements:

- univariate:

  a `data.frame` of 1D marginal discrepancy metrics.

- bivariate:

  a `data.frame` of 2D marginal discrepancy metrics.

- summary:

  a named numeric vector summarizing mean and maximum discrepancies
  across variables and pairs.

## Details

For numeric variables, 1D fidelity is measured via the two-sample
Kolmogorov–Smirnov statistic (`ks`), the exact Wasserstein-1 distance
(`w1`) between the two (weighted) empirical distributions, and
differences in (weighted) mean and standard deviation. For categorical
variables, 1D fidelity is measured via the total variation distance
(`tv`).

For 2D pairs, `eval_marginals()` computes the difference in (weighted)
Spearman rank correlation (`spearman_diff`), Kendall rank correlation
(`kendall_diff`, computed when both `weights.x` and `weights.y` are
`NULL`), and the 2D binned total variation distance (`tv_2d`) computed
on (weighted) empirical quantile bins of `y` (for numeric variables) or
factor levels (for categorical variables).

## Examples

``` r
synth <- make_copula(iris, n = 300, seed = 42)
res <- eval_marginals(synth, iris)
res$summary
#>            mean_ks             max_ks            mean_w1         mean_tv_1d 
#>         0.04500000         0.05333333         0.04697368         0.03333333 
#> mean_spearman_diff         mean_tv_2d          max_tv_2d 
#>         0.04036128         0.26933333         0.42666667 

res_sub <- eval_marginals(synth, iris, terms = ~ (Sepal.Length + Petal.Length)^2)
res_sub$bivariate
#>           var1         var2 spearman_diff kendall_diff tv_2d
#> 1 Sepal.Length Petal.Length    0.01118615   0.00544874  0.38
```
