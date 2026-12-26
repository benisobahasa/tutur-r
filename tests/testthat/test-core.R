make <- function(y_ref, y_var) {
  d <- data.frame(item = rep(seq_along(y_ref), 2),
                  variant = rep(c("a", "b"), each = length(y_ref)),
                  y = c(y_ref, y_var))
  tr_design(d, "item", "variant", "y", reference = "a")
}

test_that("bad input gives clear errors", {
  d <- data.frame(i = 1, v = "a", y = 2)
  expect_error(tr_design(d, "i", "v", "y", "a"), "0/1")
  expect_error(tr_design(d, "i", "v", "zz", "a"), "not found")
})

test_that("effect and McNemar match reference calculations", {
  ref <- c(rep(0, 15), rep(1, 5), rep(0, 80))
  var <- c(rep(1, 15), rep(0, 5), rep(0, 80))
  r <- tr_compare(make(ref, var), n_boot = 200, seed = 1)
  expect_equal(r$difference, 0.10)
  expect_equal(c(r$flips_up, r$flips_down), c(15, 5))
  expect_equal(r$p_value, binom.test(15, 20)$p.value)
  expect_true(r$conf_low < 0.10 && r$conf_high > 0.10)
})

test_that("no change gives zero effect", {
  r <- tr_compare(make(c(0, 1, 0), c(0, 1, 0)), n_boot = 100)
  expect_equal(r$difference, 0)
  expect_equal(r$p_value, 1)
})

test_that("validation counts missing variants", {
  d <- data.frame(item = c(1, 1, 2), variant = c("a", "b", "a"), y = c(0, 1, 0))
  v <- tr_validate(tr_design(d, "item", "variant", "y", "a"))
  expect_equal(v$missing_items[v$variant == "b"], 1)
})

test_that("instability separates real effects from noise", {
  run <- function(eff) {
    s <- tr_simulate(300, eff, base = 0.3, repetitions = 4, seed = 7)
    tr_instability(tr_design(s, "item", "variant", "outcome", names(eff)[1],
                             repetition = "repetition"), n_boot = 300, seed = 7)
  }
  expect_lt(abs(run(c(a = 0, b = 0))$excess), 0.03)
  expect_gt(run(c(a = 0, b = 0.4))$excess, 0.08)
})

test_that("power matches hand calculation", {
  expect_equal(tr_power(0.10, 0.20), 155)
})

test_that("transitions and report work", {
  x <- make(c(0, 0, 1), c(1, 0, 1))
  expect_equal(sum(tr_transitions(x, "a", "b")$items), 3)
  f <- tempfile()
  tr_report(x, f, n_boot = 100)
  expect_true(any(grepl("Comparisons", readLines(f))))
})
