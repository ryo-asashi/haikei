#include <Rcpp.h>
#include <cmath>
#include <algorithm>

//' Interpolate Empirical Quantiles
//'
//' Evaluates the empirical quantile function at probability vector \code{probs}
//' given a pre-sorted numeric vector \code{x}.
//'
//' @param x a numeric vector sorted in ascending order.
//' @param probs a numeric vector of probabilities in \code{[0, 1]}.
//' @param type an integer specifying the quantile type: \code{7} (default R linear
//'   interpolation) or \code{4} (linear interpolation of the empirical CDF).
//' @return Numeric vector of interpolated quantiles.
//' @keywords internal
// [[Rcpp::export]]
Rcpp::NumericVector quantile_interp_cpp(
    const Rcpp::NumericVector& x,
    const Rcpp::NumericVector& probs,
    const int type = 7
) {

  const int m = x.size();
  const int n = probs.size();
  Rcpp::NumericVector out(n);

  if (m == 0) {
    Rcpp::stop("'x' must have length >= 1.");
  }
  if (m == 1) {
    const double val = x[0];
    for (int i = 0; i < n; ++i) {
      out[i] = val;
    }
    return out;
  }

  for (int i = 0; i < n; ++i) {
    const double p = probs[i];
    if (Rcpp::NumericVector::is_na(p)) {
      out[i] = NA_REAL;
      continue;
    }
    if (p <= 0.0) {
      out[i] = x[0];
      continue;
    }
    if (p >= 1.0) {
      out[i] = x[m - 1];
      continue;
    }

    double h0;
    if (type == 4) {
      // Hyndman & Fan type 4: h = m * p (1-indexed)
      const double h = static_cast<double>(m) * p;
      if (h <= 1.0) {
        out[i] = x[0];
        continue;
      }
      h0 = h - 1.0;
    } else {
      // Hyndman & Fan type 7 (default): h = (m - 1) * p + 1 (1-indexed)
      h0 = static_cast<double>(m - 1) * p;
    }

    int lo = static_cast<int>(std::floor(h0));
    int hi = static_cast<int>(std::ceil(h0));
    if (lo < 0) lo = 0;
    if (hi >= m) hi = m - 1;
    const double frac = h0 - static_cast<double>(lo);
    out[i] = (1.0 - frac) * x[lo] + frac * x[hi];
  }

  return out;
}