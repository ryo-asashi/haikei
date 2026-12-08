# haikei

**haikei** (*背景*, “background”) generates multivariate synthetic
background datasets that consistently preserve low-dimensional (1D and
2D) marginal distributions for model interpretation, risk management,
and distribution visualization.

## Overview

In additive and functional-decomposition model explanations, evaluating
main effects, two-way interactions, and centering constraints requires
reliable estimates of 1D and 2D marginal distributions. **haikei**
resamples observed feature vectors as a whole and applies localized
numeric perturbations:

- **[`make_smoothed()`](https://ryo-asashi.github.io/haikei/reference/make_smoothed.md)**:
  Smoothed bootstrap with 1D or 2D-oriented bandwidth rules, optional
  variance-preserving shrinkage, and Gaussian or Epanechnikov kernels.
- **[`make_copula()`](https://ryo-asashi.github.io/haikei/reference/make_copula.md)**:
  Empirical beta copula sampling (Segers, Sibuya, & Tsukahara, 2017)
  with configurable tie handling and fast C++ empirical quantile
  interpolation.
- **[`make_independent()`](https://ryo-asashi.github.io/haikei/reference/make_independent.md)**:
  Independent column-wise resampling as a product-of-marginals baseline.
- **[`make_background()`](https://ryo-asashi.github.io/haikei/reference/make_background.md)**:
  Unified wrapper dispatching across `"smoothed"`, `"copula"`, and
  `"independent"`.
- **[`eval_marginals()`](https://ryo-asashi.github.io/haikei/reference/eval_marginals.md)**:
  Diagnostic utility measuring 1D (KS, Wasserstein-1, categorical TV)
  and 2D (Spearman/Kendall correlation differences, binned 2D TV)
  marginal fidelity.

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

bg_smooth <- make_smoothed(
  iris,
  n = 1000,
  bw = "SJ",
  seed = 42
)
eval_marginals(bg_smooth, iris)$summary
#>            mean_ks             max_ks            mean_w1         mean_tv_1d 
#>        0.089416667        0.113666667        0.047015029        0.007666667 
#> mean_spearman_diff         mean_tv_2d          max_tv_2d 
#>        0.043270518        0.359533333        0.519000000

bg_copula <- make_copula(
  iris,
  n = 1000,
  seed = 42
)
eval_marginals(bg_copula, iris)$summary
#>            mean_ks             max_ks            mean_w1         mean_tv_1d 
#>        0.023750000        0.028666667        0.018867174        0.007666667 
#> mean_spearman_diff         mean_tv_2d          max_tv_2d 
#>        0.024130288        0.217433333        0.359666667

bg_indep <- make_independent(
  iris,
  n = 1000,
  seed = 42
)
eval_marginals(bg_indep, iris)$summary
#>            mean_ks             max_ks            mean_w1         mean_tv_1d 
#>         0.01700000         0.02100000         0.02545833         0.02733333 
#> mean_spearman_diff         mean_tv_2d          max_tv_2d 
#>         0.60197770         0.56776667         0.70933333
```

``` r

library(ggplot2)
#> Warning: package 'ggplot2' was built under R version 4.5.3
library(colortheme)

datasets <- list(
  Original    = iris,
  Smoothed    = bg_smooth,
  Copula      = bg_copula,
  Independent = bg_indep
)

num_cols <- names(iris)[1:4]
df_1d <- do.call(rbind, lapply(names(datasets), function(m) {
  d <- datasets[[m]][num_cols]
  out <- stack(d)
  out$method <- factor(m, levels = names(datasets))
  out
}))

ggplot(df_1d, aes(x = values, color = method, linetype = method)) +
  geom_density(linewidth = 0.75) +
  facet_wrap(~ ind, scales = "free", nrow = 2) +
  scale_color_theme("ukiyoe") +
  theme_minimal() +
  theme(legend.position = "bottom")
```

![](reference/figures/README-panels-1.png)

``` r


df_2d <- do.call(rbind, lapply(names(datasets), function(m) {
  d <- datasets[[m]]
  data.frame(
    method       = factor(m, levels = names(datasets)),
    Petal.Length = d$Petal.Length,
    Petal.Width  = d$Petal.Width,
    Species      = d$Species
  )
}))

ggplot(df_2d, aes(x = Petal.Length, y = Petal.Width, color = Species)) +
  geom_point(alpha = 0.45, size = 1.2) +
  geom_density_2d(color = "grey30", linewidth = 0.3, bins = 6) +
  facet_wrap(~ method, nrow = 2) +
  scale_color_theme("ukiyoe") +
  theme_minimal() +
  theme(legend.position = "bottom")
```

![](reference/figures/README-panels-2.png)
