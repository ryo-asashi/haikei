test_that("make_smoothed preserves structure, factor levels, and moments", {
  synth <- make_smoothed(iris, n = 250, bw = "scott2d", shrink = TRUE, seed = 123)
  expect_s3_class(synth, "data.frame")
  expect_identical(nrow(synth), 250L)
  expect_identical(colnames(synth), colnames(iris))
  expect_s3_class(synth$Species, "factor")
  expect_identical(levels(synth$Species), levels(iris$Species))

  res <- eval_marginals(iris, synth)
  expect_true(res$summary["mean_ks"] < 0.15)
  expect_true(res$summary["mean_spearman_diff"] < 0.15)
})

test_that("make_copula preserves 1D marginals and dependence structure", {
  synth <- make_copula(iris, n = 500, seed = 123)
  expect_s3_class(synth, "data.frame")
  expect_identical(nrow(synth), 500L)
  expect_identical(colnames(synth), colnames(iris))
  expect_identical(levels(synth$Species), levels(iris$Species))

  res <- eval_marginals(iris, synth)
  expect_true(res$summary["mean_ks"] < 0.10)
  expect_true(res$summary["mean_spearman_diff"] < 0.10)
})

test_that("make_copula matches copula::empCopula(smoothing = 'beta') closely", {
  skip_if_not_installed("copula")
  set.seed(1)
  x <- as.matrix(iris[, 1:4])
  synth <- make_copula(x, n = 2000, ties_method = "average", seed = 42)
  expect_true(is.matrix(synth))
  expect_identical(dim(synth), c(2000L, 4L))

  ec <- copula::empCopula(x, smoothing = "beta", ties.method = "average")
  u_ref <- copula::rCopula(2000, ec)
  x_ref <- sapply(seq_len(4), function(j) {
    stats::quantile(x[, j], probs = u_ref[, j], names = FALSE)
  })
  expect_lt(max(abs(cor(synth, method = "spearman") - cor(x_ref, method = "spearman"))), 0.08)
})

test_that("make_independent breaks cross-column dependence while keeping 1D marginals", {
  indep <- make_independent(iris[, 1:4], n = 1000, seed = 42)
  expect_lt(abs(cor(indep$Petal.Length, indep$Petal.Width)), 0.15)
  res <- eval_marginals(iris[, 1:4], indep)
  expect_true(res$summary["mean_ks"] < 0.10)
})

test_that("make_background dispatches cleanly across methods", {
  for (m in c("smoothed", "copula", "indep")) {
    out <- make_background(iris, n = 50, method = m, seed = 7)
    expect_identical(nrow(out), 50L)
    expect_identical(colnames(out), colnames(iris))
  }
})
