test_that("augmented models pass their visible nodes to INLA for any input values", {
  skip_on_cran()
  local_bru_safe_inla()
  ## A crw2 model (latent nodes: 2 x the number of locations) observed at
  ## irregular integer times
  t <- c(2, 3, 5, 8, 9, 12, 14, 15, 19, 21, 22, 25, 27, 30, 31, 33, 35, 36, 38, 40)
  d <- data.frame(t = t, y = sin(t / 5) + 0.1 * cos(7 * t))
  fit <- bru(
    ~ Intercept(1) + x(t, model = "crw2"),
    bru_obs(y ~ ., data = d),
    options = list(bru_verbose = 0)
  )
  mapper <- fit$bru_info$model$effects$x$mapper
  expect_identical(which(ibm_inla_subset(mapper, multi = TRUE)), seq_along(t))
  fit_inla <- INLA::inla(y ~ f(t, model = "crw2"), data = d)
  expect_equal(
    fit$summary.hyperpar$mean,
    fit_inla$summary.hyperpar$mean,
    tolerance = 1e-3
  )
  ## Non-integer locations
  expect_no_error(
    bru(
      ~ Intercept(1) + x(t, model = "crw2"),
      bru_obs(y ~ ., data = transform(d, t = t / 3)),
      options = list(bru_verbose = 0)
    )
  )
})
