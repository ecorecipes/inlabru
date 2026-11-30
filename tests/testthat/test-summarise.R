test_that("bru_summarise() gives the moment estimators of skewness and excess kurtosis", {
  x <- rbind(
    c(0.3, 1.2, -0.7, 2.5, 0.1, -1.4, 0.9, 3.1, -0.2, 0.6),
    c(1.0, 2.0, 2.5, 0.5, 4.0, 1.5, 0.0, 1.0, 9.0, 2.0)
  )
  s <- bru_summarise(x, max_moment = 4)
  m <- function(k) rowMeans((x - rowMeans(x))^k)
  expect_equal(s$skew, m(3) / m(2)^(3 / 2))
  expect_equal(s$ekurtosis, pmax(m(4) / m(2)^2 - 3, s$skew^2 - 2))
})
