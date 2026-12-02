test_that("cv_partition() builds its grid from the grid arguments given", {
  skip_if_not_installed("terra")
  skip_if_not_installed("sf")
  samplers <- sf::st_sf(geometry = sf::st_sfc(sf::st_polygon(list(
    rbind(c(0, 0), c(10, 0), c(10, 6), c(0, 6), c(0, 0))
  ))))
  partition <- function(...) cv_partition(samplers, chess = FALSE, ...)
  expect_equal(nrow(partition(nrows = 2, ncols = 3)), 6L)
  ## terra's defaults for the arguments not given: 10 rows and 10 columns
  expect_identical(partition(), partition(nrows = 10, ncols = 10))
  expect_identical(partition(nrows = 2), partition(nrows = 2, ncols = 10))
  ## resolution, if given, instead of nrows and ncols
  expect_identical(
    partition(resolution = 2.5, nrows = 2),
    partition(resolution = 2.5)
  )
})
