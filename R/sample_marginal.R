# R/sample_marginal.R

#' Generate Synthetic Background Data via Marginal Resampling
#'
#' @description
#' `sample_marginal()` resamples each column independently from the observed data,
#' preserving exact univariate marginal distributions while removing all
#' cross-variable dependence. It serves as an independence (product-of-marginals)
#' baseline for benchmarking low-dimensional marginal estimators.
#'
#' @inheritParams sample_smoothed
#' @param replace logical; should sampling be with replacement? Defaults to `TRUE`. If `FALSE`, `n` cannot exceed `nrow(data)`.
#'
#' @return `sample_marginal()` returns an object of the same class as `data` (`data.frame` or `matrix`) with `n` rows and the same column names and factor levels.
#'
#' @examples
#' haikei <- sample_marginal(iris, n = 300)
#' head(haikei)
#' @export
#'
sample_marginal <- function(
  data,
  n = nrow(data),
  weights = NULL,
  replace = TRUE,
  seed = NULL
) {
  info <- validate_data(data)
  n <- validate_n(n)
  weights <- validate_weights(weights, info$n_obs)

  if (!isTRUE(replace) && n > info$n_obs) {
    stop("cannot draw n > nrow(data) observations when 'replace = FALSE'",
         call. = FALSE)
  }

  if (!is.null(seed)) set.seed(seed)

  cols <- vector("list", info$n_col)
  for (j in seq_len(info$n_col)) {
    x <- if (info$is_mat) data[, j] else data[[j]]
    idx <- sample.int(info$n_obs, size = n, replace = replace, prob = weights)
    cols[[j]] <- x[idx]
  }

  restore_output(cols, data, info$is_mat)
}
