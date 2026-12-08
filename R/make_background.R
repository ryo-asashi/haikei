#' Unified Interface for Generating Background Distributions
#'
#' @description
#' `make_background()` dispatches to one of the background distribution generators implemented in `haikei` (`"smoothed"`, `"copula"`, or `"independent"`).
#'
#' @inheritParams make_smoothed
#' @param method a character string specifying the generation method: `"smoothed"` ([make_smoothed()]), `"copula"` ([make_copula()]), or `"independent"` ([make_independent()]).
#' @param ... additional arguments passed to the underlying generator function.
#'
#' @return `make_background()` returns an object of the same class as `data` (`data.frame` or `matrix`) with `n` rows.
#'
#' @examples
#' bg1 <- make_background(iris, n = 200, method = "smoothed", seed = 1)
#' bg2 <- make_background(iris, n = 200, method = "copula", seed = 1)
#' @export
#'
make_background <- function(
  data,
  n = nrow(data),
  method = c("smoothed", "copula", "independent"),
  ...
) {
  method <- match.arg(method)
  switch(
    method,
    "smoothed" = make_smoothed(data = data, n = n, ...),
    "copula" = make_copula(data = data, n = n, ...),
    "independent" = make_independent(data = data, n = n, ...)
  )
}
