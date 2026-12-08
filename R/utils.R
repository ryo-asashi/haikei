# Internal input validation and helper utilities

validate_data <- function(data) {
  is_mat <- is.matrix(data)
  if (!is.data.frame(data) && !(is_mat && is.numeric(data))) {
    stop("'data' must be a data.frame or a numeric matrix.", call. = FALSE)
  }
  if (nrow(data) < 1L || ncol(data) < 1L) {
    stop("'data' must have at least 1 row and 1 column.", call. = FALSE)
  }
  if (anyNA(data)) {
    stop("'data' must not contain missing values (NA).", call. = FALSE)
  }
  list(is_mat = is_mat, n_obs = nrow(data), n_col = ncol(data))
}

validate_weights <- function(weights, n_obs) {
  if (is.null(weights)) {
    return(NULL)
  }
  if (!is.numeric(weights) || length(weights) != n_obs) {
    stop("'weights' must be a numeric vector of length nrow(data).", call. = FALSE)
  }
  if (anyNA(weights) || any(!is.finite(weights)) || any(weights < 0)) {
    stop("'weights' must contain non-negative finite values.", call. = FALSE)
  }
  if (sum(weights) <= 0) {
    stop("'weights' must have a positive sum.", call. = FALSE)
  }
  as.numeric(weights)
}

validate_n <- function(n) {
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 1L) {
    stop("'n' must be a positive integer.", call. = FALSE)
  }
  as.integer(n)
}

restore_output <- function(cols, template, is_mat) {
  if (is_mat) {
    out <- do.call(cbind, cols)
    colnames(out) <- colnames(template)
    return(out)
  }
  names(cols) <- colnames(template)
  as.data.frame(cols, stringsAsFactors = FALSE, check.names = FALSE)
}

resolve_bw_1d <- function(x, bw, adjust) {
  n_obs <- length(x)
  s <- stats::sd(x)
  if (is.na(s) || s == 0) {
    return(0)
  }
  if (is.numeric(bw)) {
    if (length(bw) != 1L || is.na(bw) || !is.finite(bw) || bw < 0) {
      stop("numeric bandwidth must be a single non-negative finite value.", call. = FALSE)
    }
    return(bw * adjust)
  }
  if (!is.character(bw) || length(bw) != 1L) {
    stop("'bw' must be a character rule name or numeric value(s).", call. = FALSE)
  }
  h <- switch(
    bw,
    "nrd0" = stats::bw.nrd0(x),
    "nrd" = stats::bw.nrd(x),
    "SJ" = stats::bw.SJ(x),
    "scott2d" = n_obs^(-1 / 6) * s,
    "silverman2d" = n_obs^(-1 / 6) * s,
    stop("unknown 'bw' rule: ", bw, ". Use 'nrd0', 'nrd', 'SJ', 'scott2d', or a numeric value.", call. = FALSE)
  )
  h * adjust
}
