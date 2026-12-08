# R/compare_marginals.R

#' Compare Low-Dimensional Marginal Distributions
#'
#' @description
#' `compare_marginals()` compares two datasets `x` and `y` across univariate marginals and bivariate joint marginals specified by `terms`, optionally incorporating observation weights, and returns the results as a tidy long-format `data.frame`.
#'
#' @details
#' For numeric variables, marginal fidelity is measured via the
#' two-sample Kolmogorov–Smirnov statistic (`"ks"`), the exact Wasserstein-1
#' distance (`"w1"`) between the two (weighted) empirical distributions, and
#' differences in (weighted) mean (`"mean"`) and standard deviation (`"sd"`,
#' computed as `x - y`). For categorical variables, fidelity is measured via
#' the total variation distance (`"tv"`).
#'
#' For pairs of variables, `compare_marginals()` computes the bivariate binned
#' total variation distance (`"tv"`) on (weighted) empirical quantile bins of
#' `y` (for numeric variables) or factor levels (for categorical variables).
#' For numeric-numeric pairs, it also computes the absolute differences in
#' (weighted) Spearman rank correlation (`"spearman"`) and Kendall rank
#' correlation (`"kendall"`, included when both `xweights` and `yweights` are
#' `NULL`).
#'
#' @param x a `data.frame` or numeric `matrix` with the same columns as `y`.
#' @param y target `data.frame` or numeric `matrix`.
#' @param xweights optional numeric vector of non-negative observation weights for `x` of length `nrow(x)`. Defaults to `NULL` (equal weights).
#' @param yweights optional numeric vector of non-negative observation weights for `y` of length `nrow(y)`. Defaults to `NULL` (equal weights).
#' @param terms optional specification of univariate and bivariate terms to evaluate: a `formula` (e.g., `~ (Sepal.Length + Sepal.Width)^2`), a `terms` object, a fitted model object, or a character vector of term labels / shorthand (e.g., `c("Sepal.Length", "Sepal.Length:Petal.Length")` or `".^2"`). Defaults to `NULL` (all univariate variables and all bivariate pairs).
#' @param bins an integer number of quantile bins per numeric axis for computing bivariate `"tv"`. Defaults to `20L`.
#'
#' @returns
#' `compare_marginals()` returns a `data.frame` with columns:
#' \item{term}{character; univariate variable name or colon-separated pair `"var1:var2"` for bivariate terms.}
#' \item{order}{integer; `1L` for univariate marginals and `2L` for bivariate pairs.}
#' \item{metric}{character; discrepancy metric name (`"ks"`, `"w1"`, `"tv"`, `"mean"`, `"sd"`, `"spearman"`, or `"kendall"`).}
#' \item{value}{numeric; computed discrepancy value.}
#'
#' @examples
#' haikei <- sample_copula(iris, n = 300, seed = 42)
#' res <- compare_marginals(haikei, iris)
#' summary(res)
#'
#' res_sub <- compare_marginals(haikei, iris, terms = ~ (Sepal.Length + Petal.Length)^2)
#' res_sub
#' @export
#'
compare_marginals <- function(
  x,
  y,
  xweights = NULL,
  yweights = NULL,
  terms = NULL,
  bins = 20L
) {
  xdat <- as.data.frame(x, stringsAsFactors = FALSE, check.names = FALSE)
  ydat <- as.data.frame(y, stringsAsFactors = FALSE, check.names = FALSE)
  if (!identical(colnames(xdat), colnames(ydat))) {
    stop("'x' and 'y' must have identical column names in the same order", call. = FALSE)
  }
  bins <- as.integer(bins)
  if (is.na(bins) || bins < 2L) {
    stop("'bins' must be an integer >= 2", call. = FALSE)
  }
  has_weights <- !is.null(xweights) || !is.null(yweights)
  xwts <- normalize_weights(xweights, nrow(xdat), "xweights")
  ywts <- normalize_weights(yweights, nrow(ydat), "yweights")
  vars <- colnames(ydat)
  p <- length(vars)
  if (is.null(terms)) {
    vars1d <- vars
    vlis2d <- if (p >= 2L) utils::combn(vars, 2L, simplify = FALSE) else list()
  } else {
    trms <- as_terms(terms, data = ydat)
    ords <- get_order(trms)
    if (any(ords > 2L)) {
      message("ignoring higher-order terms (order > 2) in 'terms'")
    }
    vars1d <- get_variables(filter_terms(trms, order = 1L), raw = TRUE)
    vlis2d <- get_variables(filter_terms(trms, order = 2L), raw = TRUE, by.term = TRUE)
    ng <- setdiff(unique(c(vars1d, unlist(vlis2d, use.names = FALSE))), vars)
    if (length(ng) > 0L) {
      stop("unknown variable(s) found in 'terms': ", paste(ng, collapse = ", "), call. = FALSE)
    }
  }
  rows <- list()

  for (j in seq_along(vars1d)) {
    var1 <- vars1d[j]
    xval <- xdat[[var1]]
    yval <- ydat[[var1]]
    if (is.numeric(xval) && is.numeric(yval)) {
      xord <- order(xval)
      yord <- order(yval)
      xvals <- xval[xord]
      xcswts <- cumsum(xwts[xord])
      yvals <- yval[yord]
      ycswts <- cumsum(ywts[yord])
      z <- sort(unique(c(xvals, yvals)))
      fg <- c(0, xcswts)[findInterval(z, xvals) + 1L]
      fr <- c(0, ycswts)[findInterval(z, yvals) + 1L]
      ks <- max(abs(fg - fr))
      w1 <- if (length(z) <= 1L) {
        0
      } else {
        sum(diff(z) * abs(fg[-length(z)] - fr[-length(z)]))
      }
      rows[[length(rows) + 1L]] <- data.frame(
        term = var1,
        order = 1L,
        metric = c("ks", "w1", "mean", "sd"),
        value = c(
          ks,
          w1,
          sum(xwts * xval) - sum(ywts * yval),
          weighted_sd(xval, xwts) - weighted_sd(yval, ywts)
        ),
        stringsAsFactors = FALSE
      )
    } else {
      lvls <- union(unique(as.character(yval)), unique(as.character(xval)))
      xp <- tapply(xwts, factor(as.character(xval), levels = lvls), sum)
      yp <- tapply(ywts, factor(as.character(yval), levels = lvls), sum)
      xp[is.na(xp)] <- 0
      yp[is.na(yp)] <- 0
      tv <- 0.5 * sum(abs(xp - yp))
      rows[[length(rows) + 1L]] <- data.frame(
        term = var1,
        order = 1L,
        metric = "tv",
        value = unname(tv),
        stringsAsFactors = FALSE
      )
    }
  }

  for (k in seq_along(vlis2d)) {
    var1 <- vlis2d[[k]][1L]
    var2 <- vlis2d[[k]][2L]
    term2 <- paste(var1, var2, sep = ":")
    xval1 <- xdat[[var1]]
    xval2 <- xdat[[var2]]
    yval1 <- ydat[[var1]]
    yval2 <- ydat[[var2]]
    ba <- weighted_bins(xval1, yval1, ywts, bins)
    bb <- weighted_bins(xval2, yval2, ywts, bins)
    xtab <- stats::xtabs(xwts ~ ba$xfac + bb$xfac)
    ytab <- stats::xtabs(ywts ~ ba$yfac + bb$yfac)
    tv2 <- 0.5 * sum(abs(xtab - ytab))
    metrics2 <- "tv"
    vals2 <- unname(tv2)
    if (is.numeric(yval1) && is.numeric(yval2)) {
      sp_diff <- abs(
        weighted_spearman(xval1, xval2, xwts) -
          weighted_spearman(yval1, yval2, ywts)
      )
      metrics2 <- c(metrics2, "spearman")
      vals2 <- c(vals2, unname(sp_diff))
      if (!has_weights) {
        kd_diff <- abs(
          stats::cor(xval1, xval2, method = "kendall") -
            stats::cor(yval1, yval2, method = "kendall")
        )
        metrics2 <- c(metrics2, "kendall")
        vals2 <- c(vals2, unname(kd_diff))
      }
    }
    rows[[length(rows) + 1L]] <- data.frame(
      term = term2,
      order = 2L,
      metric = metrics2,
      value = vals2,
      stringsAsFactors = FALSE
    )
  }

  out <- if (length(rows) == 0L) {
    data.frame(
      term = character(0),
      order = integer(0),
      metric = character(0),
      value = numeric(0),
      stringsAsFactors = FALSE
    )
  } else {
    do.call(rbind, rows)
  }
  rownames(out) <- NULL
  structure(out, class = c("dmarginals", "data.frame"))
}


normalize_weights <- function(weights, nobs, name) {
  if (is.null(weights)) {
    return(rep(1 / nobs, nobs))
  }
  if (!is.numeric(weights) || length(weights) != nobs) {
    stop("'", name, "' must be a numeric vector of length ", nobs, call. = FALSE)
  }
  if (anyNA(weights) || any(!is.finite(weights)) || any(weights < 0)) {
    stop("'", name, "' must contain non-negative finite values", call. = FALSE)
  }
  s <- sum(weights)
  if (s <= 0) {
    stop("'", name, "' must have a positive sum", call. = FALSE)
  }
  as.numeric(weights) / s
}


weighted_sd <- function(v, w) {
  mu <- sum(w * v)
  sqrt(sum(w * (v - mu)^2))
}


weighted_quantile <- function(v, w, probs) {
  ords <- order(v)
  vs <- v[ords]
  ws <- w[ords]
  mid <- cumsum(ws) - 0.5 * ws
  stats::approx(x = mid, y = vs, xout = probs, rule = 2)$y
}


weighted_bins <- function(x, y, weights, bins) {
  if (is.numeric(y)) {
    brks <- unique(weighted_quantile(y, weights, seq(0, 1, length.out = bins + 1L)))
    if (length(brks) < 2L) {
      return(list(
        xfac = factor(rep("1", length(x))),
        yfac = factor(rep("1", length(y)))
      ))
    }
    brks[1L] <- -Inf
    brks[length(brks)] <- Inf
    list(
      xfac = cut(x, breaks = brks, include.lowest = TRUE),
      yfac = cut(y, breaks = brks, include.lowest = TRUE)
    )
  } else {
    lvls <- union(unique(as.character(y)), unique(as.character(x)))
    list(
      xfac = factor(as.character(x), levels = lvls),
      yfac = factor(as.character(y), levels = lvls)
    )
  }
}


weighted_rank <- function(v, w) {
  ords <- order(v)
  vs <- v[ords]
  cw <- cumsum(w[ords])
  f_less <- c(0, cw)[findInterval(v, vs, left.open = TRUE) + 1L]
  f_leq <- c(0, cw)[findInterval(v, vs) + 1L]
  0.5 * (f_less + f_leq)
}


weighted_spearman <- function(x, y, w) {
  xrank <- weighted_rank(x, w)
  yrank <- weighted_rank(y, w)
  if (weighted_sd(xrank, w) == 0 || weighted_sd(yrank, w) == 0) {
    return(NA_real_)
  }
  stats::cov.wt(cbind(xrank, yrank), wt = w, cor = TRUE)$cor[1L, 2L]
}


#' @exportS3Method base::summary
#'
summary.dmarginals <- function(object, digits = 4L, ...) {
  if (nrow(object) == 0L) {
    return(data.frame(
      order = integer(0),
      metric = character(0),
      n = integer(0),
      mean = numeric(0),
      median = numeric(0),
      min = numeric(0),
      max = numeric(0),
      stringsAsFactors = FALSE
    ))
  }

  grp <- split(seq_len(nrow(object)), list(object$order, object$metric), drop = TRUE)
  rows <- lapply(grp, function(idx) {
    v <- object$value[idx]
    v_ok <- v[!is.na(v)]
    data.frame(
      order = object$order[idx[1L]],
      metric = object$metric[idx[1L]],
      n = length(v_ok),
      mean = if (length(v_ok) > 0L) mean(v_ok) else NA_real_,
      median = if (length(v_ok) > 0L) stats::median(v_ok) else NA_real_,
      min = if (length(v_ok) > 0L) min(v_ok) else NA_real_,
      max = if (length(v_ok) > 0L) max(v_ok) else NA_real_,
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, rows)
  ord <- order(out$order, out$metric)
  out <- out[ord, , drop = FALSE]
  rownames(out) <- NULL
  if (!is.null(digits)) {
    num_cols <- vapply(out, is.double, logical(1L))
    out[num_cols] <- lapply(out[num_cols], signif, digits = digits)
  }
  out
}
