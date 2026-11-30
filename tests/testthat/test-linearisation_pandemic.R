test_that("pandemic linearisation updates latent nodes used only through _latent", {
  skip_on_cran()
  local_bru_safe_inla()
  ## Counts in 3 groups; the iid effect u has 4 nodes, of which the data's
  ## groups reach 1-3, and the predictor uses node 4 through u_latent
  d <- data.frame(
    x = seq(0.05, 0.95, length.out = 30),
    idx = rep(1:3, 10),
    y = c(3, 2, 6, 2, 3, 5, 2, 4, 7, 3, 4, 6, 3, 5, 8, 4, 4, 8, 3, 5, 9, 5, 6, 9, 4, 6, 10, 5, 7, 11)
  )
  cmp <- ~ Intercept(1) +
    u(idx, model = "iid", n = 4, hyper = list(prec = list(initial = 0, fixed = TRUE)))
  final_state <- function(method) {
    fit <- bru(
      cmp,
      bru_obs(y ~ Intercept + u + exp(u_latent[4]) * x, family = "poisson", data = d),
      options = list(
        bru_verbose = 0,
        bru_max_iter = 20,
        bru_method = list(autodiff = method)
      )
    )
    s <- fit$bru_iinla$states[[length(fit$bru_iinla$states)]]
    c(s$Intercept, s$u)
  }
  pandemic <- final_state("pandemic")
  expect_false(pandemic[5] == 0)
  expect_equal(pandemic, final_state("fullchain"), tolerance = 1e-4)
})
