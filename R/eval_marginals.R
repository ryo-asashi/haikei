#' Evaluate 1D and 2D Marginal Fidelity
#'
#' @description
#' `eval_marginals()` compares a synthetic background dataset `x` against
#' the target dataset `y` across 1D univariate marginals and 2D bivariate pairs
#' specified by `terms`, optionally incorporating observation weights.
#'
#' @details
#' For numeric variables, 1D fidelity is measured via the two-sample
#' Kolmogorov–Smirnov statistic (`ks`), the exact Wasserstein-1 distance (`w1`)
#' between the two (weighted) empirical distributions, and differences in
#' (weighted) mean and standard deviation. For categorical variables, 1D
#' fidelity is measured via the total variation distance (`tv`).
#'
#' For 2D pairs, `eval_marginals()` computes the difference in (weighted)
#' Spearman rank correlation (`spearman_diff`), Kendall rank correlation
#' (`kendall_diff`, computed when both `weights.x` and `weights.y` are
#' `NULL`), and the 2D binned total variation distance (`tv_2d`) computed on
#' (weighted) empirical quantile bins of `y` (for numeric variables) or
#' factor levels (for categorical variables).
#'
#' @param x a `data.frame` or numeric `matrix` with the same columns as `y`.
#' @param y target `data.frame` or numeric `matrix`.
#' @param weights.x optional numeric vector of non-negative observation weights for `x` of length `nrow(x)`. Defaults to `NULL` (equal weights).
#' @param weights.y optional numeric vector of non-negative observation weights for `y` of length `nrow(y)`. Defaults to `NULL` (equal weights).
#' @param terms optional specification of 1D and 2D terms to evaluate: a `formula` (e.g., `~ (Sepal.Length + Sepal.Width)^2`), a `terms` object, a fitted model object, or a character vector of term labels / shorthand (e.g., `c("Sepal.Length", "Sepal.Length:Petal.Length")` or `".^2"`). Defaults to `NULL` (all 1D variables and all 2D pairs).
#' @param bins an integer number of quantile bins per numeric axis for computing `tv_2d`. Defaults to `20L`.
#'
#' @returns
#' `eval_marginals()` returns a list with three elements:
#' \item{univariate}{a `data.frame` of 1D marginal discrepancy metrics.}
#' \item{bivariate}{a `data.frame` of 2D marginal discrepancy metrics.}
#' \item{summary}{a named numeric vector summarizing mean and maximum discrepancies across variables and pairs.}
#'
#' @examples
#' synth <- make_copula(iris, n = 300, seed = 42)
#' res <- eval_marginals(synth, iris)
#' res$summary
#'
#' res_sub <- eval_marginals(synth, iris, terms = ~ (Sepal.Length + Petal.Length)^2)
#' res_sub$bivariate
#' @export
#'
eval_marginals <- function(
  x,
  y,
  weights.x = NULL,
  weights.y = NULL,
  terms = NULL,
  bins = 20L
) {
  d_gen <- as.data.frame(x, stringsAsFactors = FALSE, check.names = FALSE)
  d_ref <- as.data.frame(y, stringsAsFactors = FALSE, check.names = FALSE)

  if (!identical(colnames(d_gen), colnames(d_ref))) {
    stop("'x' and 'y' must have identical column names in the same order.",
         call. = FALSE)
  }
  bins <- as.integer(bins)
  if (is.na(bins) || bins < 2L) {
    stop("'bins' must be an integer >= 2.", call. = FALSE)
  }

  norm_w <- function(w, n_obs, name) {
    if (is.null(w)) {
      return(rep(1 / n_obs, n_obs))
    }
    if (!is.numeric(w) || length(w) != n_obs) {
      stop("'", name, "' must be a numeric vector of length ", n_obs, ".",
           call. = FALSE)
    }
    if (anyNA(w) || any(!is.finite(w)) || any(w < 0)) {
      stop("'", name, "' must contain non-negative finite values.",
           call. = FALSE)
    }
    s <- sum(w)
    if (s <= 0) {
      stop("'", name, "' must have a positive sum.", call. = FALSE)
    }
    as.numeric(w) / s
  }

  has_weights <- !is.null(weights.x) || !is.null(weights.y)
  w_gen <- norm_w(weights.x, nrow(d_gen), "weights.x")
  w_ref <- norm_w(weights.y, nrow(d_ref), "weights.y")

  w_sd <- function(v, w) {
    mu <- sum(w * v)
    sqrt(sum(w * (v - mu)^2))
  }

  w_quantile <- function(v, w, probs) {
    ord <- order(v)
    vs <- v[ord]
    ws <- w[ord]
    mid <- cumsum(ws) - 0.5 * ws
    stats::approx(x = mid, y = vs, xout = probs, rule = 2)$y
  }

  w_spearman <- function(a, b, w) {
    rank_w <- function(v, w) {
      ord <- order(v)
      vs <- v[ord]
      cw <- cumsum(w[ord])
      f_less <- c(0, cw)[findInterval(v, vs, left.open = TRUE) + 1L]
      f_leq <- c(0, cw)[findInterval(v, vs) + 1L]
      0.5 * (f_less + f_leq)
    }
    ra <- rank_w(a, w)
    rb <- rank_w(b, w)
    if (w_sd(ra, w) == 0 || w_sd(rb, w) == 0) {
      return(NA_real_)
    }
    stats::cov.wt(cbind(ra, rb), wt = w, cor = TRUE)$cor[1L, 2L]
  }

  vars <- colnames(d_ref)
  p <- length(vars)

  if (is.null(terms)) {
    vars_1d <- vars
    vlist_2d <- if (p >= 2L) utils::combn(vars, 2L, simplify = FALSE) else list()
  } else {
    t_obj <- as_terms(terms, data = d_ref)
    t_ord <- get_order(t_obj)
    if (any(t_ord > 2L)) {
      stop("'terms' must only contain 1D (main) and 2D (interaction) terms.",
           call. = FALSE)
    }
    vars_1d <- get_variables(filter_terms(t_obj, order = 1L), raw = TRUE)
    vlist_2d <- get_variables(filter_terms(t_obj, order = 2L), raw = TRUE, by.term = TRUE)
    bad_vars <- setdiff(unique(c(vars_1d, unlist(vlist_2d, use.names = FALSE))), vars)
    if (length(bad_vars) > 0L) {
      stop("Unknown variable(s) in 'terms': ", paste(bad_vars, collapse = ", "),
           call. = FALSE)
    }
  }

  # 1D metrics
  if (length(vars_1d) == 0L) {
    uni_df <- data.frame(
      variable = character(0), type = character(0),
      ks = numeric(0), w1 = numeric(0),
      mean_diff = numeric(0), sd_diff = numeric(0),
      tv = numeric(0), stringsAsFactors = FALSE
    )
  } else {
    uni_rows <- vector("list", length(vars_1d))
    for (j in seq_along(vars_1d)) {
      v_name <- vars_1d[j]
      x_gen <- d_gen[[v_name]]
      x_ref <- d_ref[[v_name]]
      if (is.numeric(x_gen) && is.numeric(x_ref)) {
        ord_g <- order(x_gen)
        ord_r <- order(x_ref)
        xs_g <- x_gen[ord_g]; cw_g <- cumsum(w_gen[ord_g])
        xs_r <- x_ref[ord_r]; cw_r <- cumsum(w_ref[ord_r])

        z <- sort(unique(c(xs_g, xs_r)))
        fg <- c(0, cw_g)[findInterval(z, xs_g) + 1L]
        fr <- c(0, cw_r)[findInterval(z, xs_r) + 1L]

        ks <- max(abs(fg - fr))
        w1 <- if (length(z) <= 1L) {
          0
        } else {
          sum(diff(z) * abs(fg[-length(z)] - fr[-length(z)]))
        }

        uni_rows[[j]] <- data.frame(
          variable = v_name,
          type = "numeric",
          ks = ks,
          w1 = w1,
          mean_diff = sum(w_gen * x_gen) - sum(w_ref * x_ref),
          sd_diff = w_sd(x_gen, w_gen) - w_sd(x_ref, w_ref),
          tv = NA_real_,
          stringsAsFactors = FALSE
        )
      } else {
        lvls <- union(unique(as.character(x_ref)), unique(as.character(x_gen)))
        p_gen <- tapply(w_gen, factor(as.character(x_gen), levels = lvls), sum)
        p_ref <- tapply(w_ref, factor(as.character(x_ref), levels = lvls), sum)
        p_gen[is.na(p_gen)] <- 0
        p_ref[is.na(p_ref)] <- 0
        tv <- 0.5 * sum(abs(p_gen - p_ref))
        uni_rows[[j]] <- data.frame(
          variable = v_name,
          type = "categorical",
          ks = NA_real_,
          w1 = NA_real_,
          mean_diff = NA_real_,
          sd_diff = NA_real_,
          tv = unname(tv),
          stringsAsFactors = FALSE
        )
      }
    }
    uni_df <- do.call(rbind, uni_rows)
    rownames(uni_df) <- NULL
  }

  # 2D pairs
  if (length(vlist_2d) == 0L) {
    biv_df <- data.frame(
      var1 = character(0), var2 = character(0),
      spearman_diff = numeric(0), kendall_diff = numeric(0),
      tv_2d = numeric(0), stringsAsFactors = FALSE
    )
  } else {
    bin_var <- function(v_gen, v_ref, w_r, bins) {
      if (is.numeric(v_ref)) {
        brks <- unique(w_quantile(v_ref, w_r, seq(0, 1, length.out = bins + 1L)))
        if (length(brks) < 2L) {
          return(list(
            f_gen = factor(rep("1", length(v_gen))),
            f_ref = factor(rep("1", length(v_ref)))
          ))
        }
        brks[1L] <- -Inf
        brks[length(brks)] <- Inf
        list(
          f_gen = cut(v_gen, breaks = brks, include.lowest = TRUE),
          f_ref = cut(v_ref, breaks = brks, include.lowest = TRUE)
        )
      } else {
        lvls <- union(unique(as.character(v_ref)), unique(as.character(v_gen)))
        list(
          f_gen = factor(as.character(v_gen), levels = lvls),
          f_ref = factor(as.character(v_ref), levels = lvls)
        )
      }
    }

    biv_rows <- vector("list", length(vlist_2d))
    for (k in seq_along(vlist_2d)) {
      v1_name <- vlist_2d[[k]][1L]
      v2_name <- vlist_2d[[k]][2L]
      a_gen <- d_gen[[v1_name]]; b_gen <- d_gen[[v2_name]]
      a_ref <- d_ref[[v1_name]]; b_ref <- d_ref[[v2_name]]

      if (is.numeric(a_ref) && is.numeric(b_ref)) {
        sp_diff <- abs(
          w_spearman(a_gen, b_gen, w_gen) -
            w_spearman(a_ref, b_ref, w_ref)
        )
        kd_diff <- if (!has_weights) {
          abs(
            stats::cor(a_gen, b_gen, method = "kendall") -
              stats::cor(a_ref, b_ref, method = "kendall")
          )
        } else {
          NA_real_
        }
      } else {
        sp_diff <- NA_real_
        kd_diff <- NA_real_
      }

      ba <- bin_var(a_gen, a_ref, w_ref, bins)
      bb <- bin_var(b_gen, b_ref, w_ref, bins)
      t_gen <- stats::xtabs(w_gen ~ ba$f_gen + bb$f_gen)
      t_ref <- stats::xtabs(w_ref ~ ba$f_ref + bb$f_ref)
      tv2 <- 0.5 * sum(abs(t_gen - t_ref))

      biv_rows[[k]] <- data.frame(
        var1 = v1_name,
        var2 = v2_name,
        spearman_diff = unname(sp_diff),
        kendall_diff = unname(kd_diff),
        tv_2d = unname(tv2),
        stringsAsFactors = FALSE
      )
    }
    biv_df <- do.call(rbind, biv_rows)
    rownames(biv_df) <- NULL
  }

  safe_mean <- function(x) if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE)
  safe_max <- function(x) if (all(is.na(x))) NA_real_ else max(x, na.rm = TRUE)

  summary_vec <- c(
    mean_ks = safe_mean(uni_df$ks),
    max_ks = safe_max(uni_df$ks),
    mean_w1 = safe_mean(uni_df$w1),
    mean_tv_1d = safe_mean(uni_df$tv),
    mean_spearman_diff = safe_mean(biv_df$spearman_diff),
    mean_tv_2d = safe_mean(biv_df$tv_2d),
    max_tv_2d = safe_max(biv_df$tv_2d)
  )

  list(univariate = uni_df, bivariate = biv_df, summary = summary_vec)
}
