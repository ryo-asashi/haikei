
<!-- README.md is generated from README.Rmd. Please edit that file -->

# haikei

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)

<!-- badges: end -->

**haikei** (背景, “background”) generates multivariate synthetic
background datasets that consistently preserve low-dimensional (1D and
2D) marginal distributions for model interpretation, risk management,
and distribution visualization.

## Overview

In additive and functional-decomposition model explanations, evaluating
main effects, two-way interactions, and centering constraints requires
reliable estimates of 1D and 2D marginal distributions. **haikei**
resamples observed feature vectors as a whole and applies localized
numeric perturbations:

- **`sample_smoothed()`**: Smoothed bootstrap with 1D or 2D-oriented
  bandwidth rules, optional variance-preserving shrinkage, and Gaussian
  or Epanechnikov kernels.
- **`sample_copula()`**: Empirical beta copula sampling (Segers, Sibuya,
  & Tsukahara, 2017) with configurable tie handling and fast C++
  empirical quantile interpolation.
- **`sample_marginal()`**: Column-wise marginal resampling as a
  product-of-marginals baseline.
- **`compare_marginals()`**: Diagnostic utility measuring 1D (KS,
  Wasserstein-1, categorical TV) and 2D (Spearman/Kendall correlation
  differences, binned 2D TV) marginal fidelity.

Non-numeric columns (`factor`, `character`, `logical`) are preserved
directly from the resampled rows.

## Installation

You can install the development version of **haikei** from
[GitHub](https://github.com/ryo-asashi/haikei) with:

``` r
# install.packages("pak")
pak::pak("ryo-asashi/haikei")
```

## Example

``` r
library(haikei)

haikei_smooth <- sample_smoothed(
  iris,
  n = 1000,
  bw = "SJ",
  seed = 42
)
haikei_smooth |> head()
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1     5.270227    3.901867     1.696544  0.23915798     setosa
#> 2     5.756023    2.894512     3.688533  1.44027597 versicolor
#> 3     5.795036    2.762271     4.580652  1.18468595 versicolor
#> 4     6.697190    2.890668     5.182945  2.14136569  virginica
#> 5     5.951052    2.748127     4.782331  2.01975207  virginica
#> 6     5.286280    3.661239     1.597749  0.07299925     setosa
haikei_smooth |> compare_marginals(iris) |> summary()
#>   order   metric  n       mean    median       min      max
#> 1     1       ks  4  0.0894200 0.0893300  0.065330 0.113700
#> 2     1     mean  4 -0.0006985 0.0003676 -0.013470 0.009941
#> 3     1       sd  4  0.0007251 0.0024250 -0.008888 0.006938
#> 4     1       tv  1  0.0076670 0.0076670  0.007667 0.007667
#> 5     1       w1  4  0.0470200 0.0436700  0.035880 0.064830
#> 6     2  kendall  6  0.0544200 0.0551900  0.020320 0.090680
#> 7     2 spearman  6  0.0432700 0.0499700  0.016380 0.060360
#> 8     2       tv 10  0.3595000 0.4085000  0.180300 0.519000

haikei_copula <- sample_copula(
  iris,
  n = 1000,
  seed = 42
)
haikei_copula |> head()
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1     5.100000    3.515718     1.500000         0.2     setosa
#> 2     5.500000    2.900000     3.803803         1.3 versicolor
#> 3     6.000000    2.800000     4.500000         1.3 versicolor
#> 4     6.700000    3.000000     5.100000         2.3  virginica
#> 5     5.437182    2.800000     5.100000         1.9  virginica
#> 6     5.400000    3.600000     1.500000         0.2     setosa
haikei_copula |> compare_marginals(iris) |> summary()
#>   order   metric  n      mean    median       min      max
#> 1     1       ks  4  0.023750  0.024170  0.018000 0.028670
#> 2     1     mean  4 -0.002740 -0.006448 -0.014780 0.016710
#> 3     1       sd  4 -0.003760 -0.002569 -0.012800 0.002897
#> 4     1       tv  1  0.007667  0.007667  0.007667 0.007667
#> 5     1       w1  4  0.018870  0.020280  0.008374 0.026530
#> 6     2  kendall  6  0.024520  0.025710  0.006102 0.042700
#> 7     2 spearman  6  0.024130  0.023720  0.002554 0.045860
#> 8     2       tv 10  0.217400  0.263300  0.066000 0.359700

haikei_marginal <- sample_marginal(
  iris,
  n = 1000,
  seed = 42
)
haikei_marginal |> head()
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1          5.3         3.9          5.2         2.1 versicolor
#> 2          5.6         2.8          1.5         0.2 versicolor
#> 3          6.1         3.0          1.4         0.1     setosa
#> 4          6.7         2.7          4.0         1.6     setosa
#> 5          5.6         3.1          4.2         1.5     setosa
#> 6          5.3         3.0          1.6         1.2     setosa
haikei_marginal |> compare_marginals(iris) |> summary()
#>   order   metric  n      mean    median       min       max
#> 1     1       ks  4  0.017000  0.017330  0.012330 0.0210000
#> 2     1     mean  4 -0.001125 -0.002633 -0.024630 0.0254000
#> 3     1       sd  4 -0.009172 -0.008170 -0.021110 0.0007641
#> 4     1       tv  1  0.027330  0.027330  0.027330 0.0273300
#> 5     1       w1  4  0.025460  0.022720  0.008933 0.0474700
#> 6     2  kendall  6  0.456000  0.433300  0.084480 0.8886000
#> 7     2 spearman  6  0.602000  0.589700  0.177200 1.0540000
#> 8     2       tv 10  0.567800  0.598200  0.301000 0.7093000
```

    #> Warning: package 'ggplot2' was built under R version 4.5.3

<img src="man/figures/README-panels-1.png" width="100%" /><img src="man/figures/README-panels-2.png" width="100%" />
