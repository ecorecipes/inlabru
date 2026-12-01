test_that("materncov.bands() gives a covariance band for a known variance", {
  skip_on_cran()
  local_bru_safe_inla()
  dist <- c(0, 0.25, 0.5, 1, 2)
  lr <- list(mean = 0, sd = 0.3)
  b <- materncov.bands("R2", dist, log.range = lr, log.variance = list(mean = 0, sd = 0))
  matern_corr <- function(d, range, nu = 1) {
    kappa <- sqrt(8 * nu) / range
    ifelse(d == 0, 1, (kappa * d)^nu * besselK(kappa * d, nu) / (2^(nu - 1) * gamma(nu)))
  }
  ## With variance 1, the covariance band is the correlation at the ends of
  ## the band's log-range interval
  r <- exp(lr$mean + c(-1, 1) * sqrt(qchisq(0.95, 2)) * lr$sd)
  expect_equal(b$lower, matern_corr(dist, r[1]))
  expect_equal(b$upper, matern_corr(dist, r[2]))
  ## Without any uncertainty, the band is the median curve
  b0 <- materncov.bands(
    "R2",
    dist,
    log.range = list(mean = 0, sd = 0),
    log.variance = list(mean = 0, sd = 0)
  )
  expect_identical(b0$lower, b0$median)
  expect_identical(b0$upper, b0$median)
})
