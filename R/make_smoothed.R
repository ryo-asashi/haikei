#' Generate Synthetic Background Data via Smoothed Bootstrap
#'
#' @description
#' `make_smoothed()` resamples observed feature vectors and adds kernel noise
#' to numeric variables while keeping non-numeric (categorical) variables
#' unchanged. By choosing bandwidths aimed at 1D or 2D density estimation,
#' it produces a single multivariate dataset with consistent low-dimensional
#' marginal distributions.
#'
#' @details
#' Given `n` resampled row indices \eqn{I_1, \dots, I_n} drawn with replacement
#' from \code{1:nrow(data)}, each numeric column \eqn{x} is perturbed as
#' \deqn{x^*_k = x_{I_k} + \varepsilon_k,}
#' where \eqn{\varepsilon_k} is zero-mean kernel noise with standard deviation
#' equal to the selected bandwidth \eqn{h}. When \code{shrink = TRUE}, variance-
#' preserving shrinkage (Silverman, 1986; Jones, 1991) is applied:
#' \deqn{x^*_k = \bar{x} + \frac{x_{I_k} - \bar{x} + \varepsilon_k}{\sqrt{1 + h^2 / s_x^2}},}
#' which preserves the sample mean and variance of each numeric variable.
#'
#' @param data a `data.frame` or numeric `matrix` containing the observed data.
#' @param n a positive integer specifying the number of synthetic observations to generate. Defaults to `nrow(data)`.
#' @param weights an optional numeric vector of non-negative observation weights of length `nrow(data)`.
#' @param bw bandwidth specification for numeric columns. Either a character rule (`"nrd0"`, `"nrd"`, `"SJ"`, `"scott2d"`, `"silverman2d"`), a single numeric scalar applied to all numeric columns, or a numeric vector matching the number of numeric columns.
#' @param adjust a positive numeric multiplier applied to the selected bandwidth. Defaults to `1`.
#' @param shrink logical; if `TRUE` (default), applies variance-preserving shrinkage to each perturbed numeric column.
#' @param kernel smoothing kernel family: `"gaussian"` (default) or `"epanechnikov"`.
#' @param seed optional integer seed for reproducibility.
#'
#' @return `make_smoothed()` returns an object of the same class as `data` (`data.frame` or `matrix`) with `n` rows and the same column names and factor levels.
#'
#' @seealso [make_background()]
#'
#' @examples
#' synth <- make_smoothed(iris[, 1:4], n = 200, bw = "scott2d", seed = 42)
#' head(synth)
#' @export
#'
make_smoothed <- function(
  data,
  n = nrow(data),
  weights = NULL,
  bw = "nrd0",
  adjust = 1,
  shrink = TRUE,
  kernel = c("gaussian", "epanechnikov"),
  seed = NULL
) {
  info <- validate_data(data)
  n <- validate_n(n)
  weights <- validate_weights(weights, info$n_obs)
  kernel <- match.arg(kernel)

  if (!is.numeric(adjust) || length(adjust) != 1L || is.na(adjust) ||
      !is.finite(adjust) || adjust < 0) {
    stop("'adjust' must be a single non-negative finite number.", call. = FALSE)
  }

  if (!is.null(seed)) set.seed(seed)

  idx <- sample.int(info$n_obs, size = n, replace = TRUE, prob = weights)
  is_num <- if (info$is_mat) {
    rep(TRUE, info$n_col)
  } else {
    vapply(data, is.numeric, logical(1L))
  }
  n_num <- sum(is_num)

  if (is.numeric(bw) && length(bw) > 1L) {
    if (length(bw) != n_num) {
      stop("Numeric 'bw' vector must have length equal to the number of numeric columns (",
           n_num, ").", call. = FALSE)
    }
    bw_vec <- bw
  } else {
    bw_vec <- NULL
  }

  cols <- vector("list", info$n_col)
  num_counter <- 0L
  for (j in seq_len(info$n_col)) {
    x <- if (info$is_mat) data[, j] else data[[j]]
    if (!is_num[j]) {
      cols[[j]] <- x[idx]
      next
    }
    num_counter <- num_counter + 1L
    bw_arg <- if (is.null(bw_vec)) bw else bw_vec[num_counter]
    h <- resolve_bw_1d(x, bw = bw_arg, adjust = adjust)
    x_res <- as.numeric(x[idx])

    if (h == 0) {
      cols[[j]] <- x_res
      next
    }

    eps <- if (kernel == "gaussian") {
      stats::rnorm(n, mean = 0, sd = h)
    } else {
      # Beta(2, 2) mapped to [-1, 1] has Epanechnikov density with variance 1/5
      sqrt(5) * h * (2 * stats::rbeta(n, 2, 2) - 1)
    }

    if (shrink) {
      mu <- if (is.null(weights)) mean(x) else stats::weighted.mean(x, weights)
      v <- if (is.null(weights)) {
        stats::var(x)
      } else {
        w_norm <- weights / sum(weights)
        sum(w_norm * (x - mu)^2)
      }
      if (!is.na(v) && v > 0) {
        cols[[j]] <- mu + (x_res - mu + eps) / sqrt(1 + h^2 / v)
      } else {
        cols[[j]] <- x_res + eps
      }
    } else {
      cols[[j]] <- x_res + eps
    }
  }

  restore_output(cols, data, info$is_mat)
}
