test_that("besag2 components have twice the graph's size", {
  skip_on_cran()
  local_bru_safe_inla()
  n <- 8
  e <- rbind(cbind(1:3, 2:4), cbind(5:7, 6:8), cbind(1:4, 5:8))
  W <- Matrix::sparseMatrix(
    i = c(e[, 1], e[, 2]),
    j = c(e[, 2], e[, 1]),
    x = 1,
    dims = c(n, n)
  )
  cmp <- bru_comp_list(~ x(idx, model = "besag2", graph = W) - 1)
  expect_equal(cmp$x$main$n, 2 * n)
  cmp <- bru_comp_list(~ x(idx, model = "besag", graph = W) - 1)
  expect_equal(cmp$x$main$n, n)

  ## The component fits without n
  u <- c(-0.6, -0.2, 0.3, 0.5, -0.4, 0.1, 0.4, 0.6)
  d <- data.frame(
    idx = 1:(2 * n),
    y = c(2, 3, 5, 4, 1, 2, 4, 6, 2, 1, 4, 5, 1, 3, 3, 4)
  )
  fit <- bru(
    ~ Intercept(1) + x(idx, model = "besag2", graph = W),
    bru_obs(y ~ ., family = "poisson", data = d),
    options = list(bru_verbose = 0)
  )
  expect_false(is.null(fit$summary.hyperpar))
  expect_equal(nrow(fit$summary.random$x), 2 * n)
})
