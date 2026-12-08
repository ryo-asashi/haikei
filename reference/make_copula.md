# Generate Synthetic Background Data via Empirical Beta Copula

`make_copula()` generates synthetic multivariate observations using the
empirical beta copula (Segers, Sibuya, & Tsukahara, 2017) for numeric
variables while keeping non-numeric (categorical) variables unchanged on
resampled rows.

## Usage

``` r
make_copula(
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

`make_copula()` returns an object of the same class as `data`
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

## See also

[`make_background()`](https://ryo-asashi.github.io/haikei/reference/make_background.md)

## Examples

``` r
synth <- make_copula(iris, n = 200, seed = 42)
head(synth)
#>   Sepal.Length Sepal.Width Petal.Length Petal.Width    Species
#> 1      5.50000    3.684271          1.5    0.200000     setosa
#> 2      5.70000    2.900000          4.0    1.394967 versicolor
#> 3      6.30000    2.800000          4.7    0.400000 versicolor
#> 4      6.65906    3.000000          5.1    2.300000  virginica
#> 5      5.60000    2.900000          5.0    2.023760  virginica
#> 6      5.40000    3.800000          1.5    0.200000     setosa
```
