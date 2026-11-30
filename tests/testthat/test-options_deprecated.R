test_that("deprecated options without a replacement are ignored", {
  msgs <- character(0)
  opts <- withCallingHandlers(
    bru_options_deprecated(as.bru_options(list(mesh = "anything", run = FALSE))),
    warning = function(w) {
      msgs <<- c(msgs, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  expect_true(any(grepl("Ignoring deprecated global options 'mesh'", msgs)))
  expect_true(any(grepl("'run' to new option(s) 'bru_run'", msgs, fixed = TRUE)))
  expect_identical(names(opts), "bru_run")
})
