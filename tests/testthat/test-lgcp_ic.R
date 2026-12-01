test_that("lgcp_IC() for an intercept-only predictor", {
  skip_on_cran()
  local_bru_safe_inla()
  withr::local_seed(1L)
  pts <- data.frame(x = sort(runif(30, 0, 10)))
  mesh <- fmesher::fm_mesh_1d(seq(0, 10, by = 1))
  fit <- lgcp(~ Intercept(1),
    data = pts, formula = x ~ ., domain = list(x = mesh),
    options = list(control.compute = list(dic = TRUE, waic = TRUE))
  )
  ic <- lgcp_IC(fit, pts, Intercept, domain = list(x = mesh), samplers = NULL, n.samples = 100L)
  expect_true(all(is.finite(ic$IC)))
})
