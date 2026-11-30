test_that("bru_initial can be a previous bru() fit", {
  skip_on_cran()
  local_bru_safe_inla()
  d <- data.frame(x = seq(-2, 2, length.out = 50))
  d$y <- 1 + exp(0.5) * d$x + 0.5 * sin(7 * d$x)
  cmp <- ~ Intercept(1) + beta(1)
  lik <- bru_obs(y ~ Intercept + exp(beta) * x, data = d)
  fit <- bru(cmp, lik, options = list(bru_max_iter = 3))
  ## Continuing through the option gives what bru_rerun() gives
  fit2 <- bru(cmp, lik, options = list(bru_initial = fit, bru_max_iter = 2))
  expect_s3_class(fit2, "bru")
  rr <- bru_rerun(fit, options = list(bru_max_iter = 2))
  expect_equal(fit2$summary.fixed$mean, rr$summary.fixed$mean, tolerance = 1e-4)
})
