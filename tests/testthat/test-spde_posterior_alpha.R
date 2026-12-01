test_that("spde.posterior() draws the Matern curves for the model's alpha", {
  skip_on_cran()
  local_bru_safe_inla()
  mesh <- fmesher::fm_mesh_2d_inla(
    loc.domain = cbind(c(0, 1, 1, 0), c(0, 0, 1, 1)),
    max.edge = 0.2
  )
  spde <- INLA::inla.spde2.pcmatern(
    mesh,
    alpha = 1.5,
    prior.range = c(0.3, 0.5),
    prior.sigma = c(1, 0.5)
  )
  d <- expand.grid(x = seq(0.05, 0.95, length.out = 10), y = seq(0.05, 0.95, length.out = 10))
  d$z <- sin(2 * pi * d$x) + cos(2 * pi * d$y) + 0.3 * sin(13 * d$x * d$y)
  fit <- bru(
    ~ Intercept(1) + field(cbind(x, y), model = spde),
    bru_obs(z ~ ., data = d),
    options = list(bru_verbose = 0)
  )
  log_range <- INLA::inla.spde.result(fit, "field", spde)$summary.log.range.nominal$mean
  matern_corr <- function(d, range, nu) {
    kappa <- sqrt(8 * nu) / range
    ifelse(d == 0, 1, (kappa * d)^nu * besselK(kappa * d, nu) / (2^(nu - 1) * gamma(nu)))
  }
  ## alpha = 1.5 on a 2-D mesh: nu = 0.5, the exponential correlation
  corr <- spde.posterior(fit, "field", what = "matern.correlation", alpha = 1.5)
  expect_equal(corr$median, matern_corr(corr$x, exp(log_range), 0.5))
  ## Without alpha, and as the model does not record it, alpha = 2 (nu = 1)
  corr <- spde.posterior(fit, "field", what = "matern.correlation")
  expect_equal(corr$median, matern_corr(corr$x, exp(log_range), 1))
})
