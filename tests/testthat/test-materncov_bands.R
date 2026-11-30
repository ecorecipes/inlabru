test_that("materncov.bands() gives the correlation band's bounds in order", {
  skip_on_cran()
  local_bru_safe_inla()
  ## log(range) ~ N(0, 0.3^2) on R^2 with alpha = 2 (nu = 1)
  dist <- c(0, 0.25, 0.5, 1, 2)
  b <- materncov.bands("R2", dist, log.range = list(mean = 0, sd = 0.3), quantile = 0.95)
  matern_corr <- function(d, range, nu = 1) {
    kappa <- sqrt(8 * nu) / range
    ifelse(d == 0, 1, (kappa * d)^nu * besselK(kappa * d, nu) / (2^(nu - 1) * gamma(nu)))
  }
  ## The correlation increases with the range at every distance
  range_q <- exp(qnorm(c(0.025, 0.5, 0.975), mean = 0, sd = 0.3))
  expect_equal(b$lower, matern_corr(dist, range_q[1]))
  expect_equal(b$median, matern_corr(dist, range_q[2]))
  expect_equal(b$upper, matern_corr(dist, range_q[3]))
})
