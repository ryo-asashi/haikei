test_that("sample_smoothed preserves structure, factor levels, and moments", {
  haikei <- sample_smoothed(iris, n = 250, bw = "scott2d", shrink = TRUE, seed = 123)
  expect_s3_class(haikei, "data.frame")
  expect_identical(nrow(haikei), 250L)
  expect_identical(colnames(haikei), colnames(iris))
  expect_s3_class(haikei$Species, "factor")
  expect_identical(levels(haikei$Species), levels(iris$Species))

  res <- summary(compare_marginals(iris, haikei))
  expect_true(res[res$metric == "ks", "mean"] < 0.15)
  expect_true(res[res$metric == "spearman", "mean"] < 0.15)
})


test_that("sample_copula preserves univariate marginals and dependence structure", {
  haikei <- sample_copula(iris, n = 500, seed = 123)
  expect_s3_class(haikei, "data.frame")
  expect_identical(nrow(haikei), 500L)
  expect_identical(colnames(haikei), colnames(iris))
  expect_identical(levels(haikei$Species), levels(iris$Species))

  res <- summary(compare_marginals(iris, haikei))
  expect_true(res[res$metric == "ks", "mean"] < 0.10)
  expect_true(res[res$metric == "spearman", "mean"] < 0.10)
})


test_that("sample_marginal breaks cross-column dependence while keeping univariate marginals", {
  haikei <- sample_marginal(iris[, 1:4], n = 1000, seed = 42)
  expect_lt(abs(cor(haikei$Petal.Length, haikei$Petal.Width)), 0.15)
  res <- summary(compare_marginals(iris[, 1:4], haikei))
  expect_true(res[res$metric == "ks", "mean"] < 0.10)
})
