# Generate Synthetic Background Data via Empirical Beta Copula

`sample_copula()` generates synthetic multivariate observations using
the empirical beta copula (Segers, Sibuya, & Tsukahara, 2017) for
numeric variables while keeping non-numeric (categorical) variables
unchanged on resampled rows.

## Usage

``` r
sample_copula(
  data,
  n = nrow(data),
  weights = NULL,
  ties.method = c("random", "average", "min", "max"),
  quantile.type = 7L,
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

- ties.method:

  a character string passed to
  [`base::rank()`](https://rdrr.io/r/base/rank.html) specifying how tied
  numeric values are handled: `"random"` (default), `"average"`,
  `"min"`, or `"max"`.

- quantile.type:

  an integer specifying the empirical quantile interpolation rule: `7L`
  (default, standard R linear interpolation) or `4L` (linear
  interpolation of the empirical CDF).

- seed:

  optional integer seed for reproducibility.

## Value

`sample_copula()` returns an object of the same class as `data`
(`data.frame` or `matrix`) with `n` rows and the same column names and
factor levels.

## Details

For each resampled observation \\I_k \in \\1, \dots, m\\\\, the rank
\\R\_{I_k, j}\\ of numeric variable \\j\\ is used to draw an independent
uniform-scale perturbation from a Beta distribution: \$\$U\_{kj} \sim
\mathrm{Beta}(R\_{I_k, j},\\ m + 1 - R\_{I_k, j}).\$\$ The generated
pseudo-observations \\U\_{kj}\\ are then mapped back to the original
scale via the empirical quantile function of variable \\j\\, preserving
each univariate marginal distribution without requiring bandwidth
selection.

## References

Segers, J., Sibuya, M., & Tsukahara, H. (2017). The empirical beta
copula. *Journal of Multivariate Analysis*, 155, 35–51.

## Examples

``` r
haikei <- sample_copula(iris, n = 300)
head(haikei)
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1     6.753985    3.000000     6.000000      2.1000  virginica
#> 2     6.400000    3.000000     5.016147      2.0000  virginica
#> 3     4.900000    3.100000     1.600000      0.1000     setosa
#> 4     5.500000    2.600000     4.800000      2.1531  virginica
#> 5     5.800000    2.700000     4.400000      1.3000 versicolor
#> 6     5.900000    2.644273     3.900000      1.3000 versicolor
```
