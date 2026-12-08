#' Generate Synthetic Background Data via Empirical Beta Copula
#'
#' @description
#' `make_copula()` generates synthetic multivariate observations using the
#' empirical beta copula (Segers, Sibuya, & Tsukahara, 2017) for numeric
#' variables while keeping non-numeric (categorical) variables unchanged on
#' resampled rows.
#'
#' @details
#' For each resampled observation \eqn{I_k \in \{1, \dots, m\}}, the rank
#' \eqn{R_{I_k, j}} of numeric variable \eqn{j} is used to draw an independent
#' uniform-scale perturbation from a Beta distribution:
#' \deqn{U_{kj} \sim \mathrm{Beta}(R_{I_k, j},\; m + 1 - R_{I_k, j}).}
#' The generated pseudo-observations \eqn{U_{kj}} are then mapped back to the
#' original scale via the empirical quantile function of variable \eqn{j},
#' preserving each univariate marginal distribution without requiring bandwidth
#' selection.
#'
#' @inheritParams make_smoothed
#' @param ties.method a character string passed to [base::rank()] specifying how tied numeric values are handled: `"random"` (default), `"average"`, `"min"`, or `"max"`.
#' @param quantile.type an integer specifying the empirical quantile interpolation rule: `7L` (default, standard R linear interpolation) or `4L` (linear interpolation of the empirical CDF).
#'
#' @return `make_copula()` returns an object of the same class as `data` (`data.frame` or `matrix`) with `n` rows and the same column names and factor levels.
#'
#' @references
#' Segers, J., Sibuya, M., & Tsukahara, H. (2017). The empirical beta copula. *Journal of Multivariate Analysis*, 155, 35–51.
#'
#' @seealso [make_background()]
#'
#' @examples
#' synth <- make_copula(iris, n = 200, seed = 42)
#' head(synth)
#' @export
#'
make_copula <- function(
  data,
  n = nrow(data),
  weights = NULL,
  ties.method = c("random", "average", "min", "max"),
  quantile.type = 7L,
  seed = NULL
) {
  info <- validate_data(data)
  n <- validate_n(n)
  weights <- validate_weights(weights, info$n_obs)
  ties.method <- match.arg(ties.method)

  quantile.type <- as.integer(quantile.type)
  if (!quantile.type %in% c(4L, 7L)) {
    stop("'quantile.type' must be 7L or 4L.", call. = FALSE)
  }

  if (!is.null(seed)) set.seed(seed)

  m <- info$n_obs
  idx <- sample.int(m, size = n, replace = TRUE, prob = weights)

  cols <- vector("list", info$n_col)
  for (j in seq_len(info$n_col)) {
    x <- if (info$is_mat) data[, j] else data[[j]]
    if (!is.numeric(x)) {
      cols[[j]] <- x[idx]
      next
    }

    x_num <- as.numeric(x)
    ranks <- rank(x_num, ties.method = ties.method)
    r_sel <- ranks[idx]
    u <- stats::rbeta(n, shape1 = r_sel, shape2 = m + 1 - r_sel)
    x_sorted <- sort(x_num)
    cols[[j]] <- quantile_interp_cpp(x_sorted, u, type = quantile.type)
  }

  restore_output(cols, data, info$is_mat)
}
