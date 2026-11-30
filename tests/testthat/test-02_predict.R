test_that("bru: factor component", {
  skip_on_cran()
  local_bru_safe_inla()

  # Required for reproducible predict() and generate() output.
  withr::local_seed(1234L)

  input.df <- data.frame(x = cos(1:10), zz = rep(c(1, 10), each = 5))
  input.df <- within(input.df, {
    y <- 5 +
      2 * cos(1:10) +
      rnorm(10, mean = 0, sd = 1)[zz] +
      rnorm(10, mean = 0, sd = 0.1)
  })

  # Fit a model with fixed effect 'x' and intercept 'Intercept'

  fit <- bru(
    y ~ x + z(zz, model = "iid", mapper = bm_index(10)),
    family = "gaussian",
    data = input.df
  )

  # Predict posterior statistics of 'x'

  skip_if_not_installed("sn")
  xpost <- predict(
    fit,
    newdata = NULL,
    formula = ~ x_latent + fit$summary.random$z$mean[1],
    n.samples = 5,
    seed = 12345L
  )

  xpost2 <- predict(
    fit,
    newdata = NULL,
    formula = ~ {
      tmp <- c(
        a = x_latent,
        b = exp(x_latent)
      )
      c(tmp, a_b = sum(tmp), c = as.vector(diff(tmp)))
    },
    n.samples = 5,
    seed = 12345L
  )

  xpost3 <- predict(
    fit,
    newdata = NULL,
    formula = ~ {
      tmp <- c(
        a = x_latent,
        b = exp(x_latent)
      )
      data.frame(A = 2, B = tmp, C = c(sum(tmp), as.vector(diff(tmp))))
    },
    n.samples = 5,
    seed = 12345L
  )

  # The default statistics include mean, standard deviation,
  # the 2.5% quantile, the median, the 97.5% quantile
  expect_s3_class(xpost, "data.frame")
  expect_identical(nrow(xpost), 1L)

  expect_s3_class(xpost, "data.frame")
  expect_identical(nrow(xpost2), 4L)
  expect_identical(rownames(xpost2), c("a", "b", "a_b", "c"))

  xipost <- generate(
    fit,
    newdata = NULL,
    formula = ~ c(
      Intercept = Intercept_latent,
      x = x_latent
    ),
    n.samples = 5,
    seed = 12345L
  )

  expect_true(is.matrix(xipost))
  expect_identical(rownames(xipost), c("Intercept", "x"))

  # Evaluate effect with _eval feature

  xpost4 <- generate(
    fit,
    newdata = NULL,
    formula = ~ c(
      z_eval(c(1, 2, 11, 12, 12)),
      z_eval(c(1, 2, 11, 12, 12))
    ),
    n.samples = 5,
    seed = 12345L
  )

  # The first four rows should equal the last 5 rows.
  expect_identical(
    xpost4[1:5, , drop = FALSE],
    xpost4[6:10, , drop = FALSE]
  )
  # The index 12 values should be equal.
  expect_identical(
    xpost4[4, , drop = FALSE],
    xpost4[5, , drop = FALSE]
  )
  # The columns should all different values
  expect_equal(
    sum(xpost4[, 1] == xpost4[, 2]),
    0
  )

  xpost5 <- predict(
    fit,
    newdata = NULL,
    formula = ~ z_eval(c(1, 11)) * Precision_for_z^0.5,
    n.samples = 500,
    seed = 12345L
  )

  # sd for z(11) should be close to 1
  expect_equal(mean(xpost5[2, "sd"]), 1, tolerance = hitol)
})


test_that("bru: predict with _eval", {
  skip_on_cran()
  local_bru_safe_inla()

  # Required for reproducible predict() and generate() output.
  withr::local_seed(1234L)

  data <- data.frame(
    z = rnorm(501),
    u = seq(1, 5, length.out = 501)
  )
  u_mapper <- bru_mapper(
    fmesher::fm_mesh_1d(
      seq(1, 5, length.out = 51)
    ),
    indexed = FALSE
  )
  fit <- bru(
    z ~ -1 + fun(u, model = "rw2", mapper = u_mapper),
    family = "gaussian",
    data = data
  )

  skip_if_not_installed("sn")
  pred <- {
    set.seed(123L)
    predict(
      fit,
      newdata = data.frame(u = seq(-1, 6, by = 0.1)),
      formula = ~ data.frame(
        A = fun,
        B = fun_eval(u)
      ),
      seed = 1234L,
      n.samples = 10L
    )
  }

  expect_equal(pred$B, pred$A)
})


test_that("bru: _eval in the predictor", {
  skip_on_cran()
  local_bru_safe_inla()

  withr::local_seed(1L)
  n <- 50
  data <- data.frame(x = seq_len(n), y = rnorm(n, sin(seq_len(n) / 8), 0.3))
  cmp <- ~ Intercept(1) +
    field(x, model = "rw1", values = seq_len(n), scale.model = TRUE)

  # field_eval(x) gives the same values as field, but through the general
  # predictor evaluation
  fit_eval <- bru(
    cmp,
    bru_obs(y ~ Intercept + field_eval(x), data = data),
    options = list(bru_method = list(autodiff = "fullchain"))
  )
  fit <- bru(cmp, bru_obs(y ~ Intercept + field, data = data))

  expect_equal(
    fit_eval$summary.fixed$mean,
    fit$summary.fixed$mean,
    tolerance = lowtol
  )
  expect_equal(
    fit_eval$summary.random$field$mean,
    fit$summary.random$field$mean,
    tolerance = lowtol
  )
})
