# Wide table of paired cell means for one model
tr_pairs <- function(cells, model, a, b) {
  d <- cells[cells$model == model, ]
  merge(d[d$variant == a, c("item", "outcome")],
        d[d$variant == b, c("item", "outcome")],
        by = "item", suffixes = c("_ref", "_var"))
}

#' Compare each variant with the reference, within each model
#'
#' The estimate is the mean within-item difference in outcome rate
#' (variant minus reference). The interval is a percentile bootstrap over
#' items. The p-value is the exact McNemar test on per-item majority
#' outcomes; items tied across repetitions are left out of the test only.
#' `p_adjusted` corrects across all rows returned.
#'
#' @param design A [tr_design()].
#' @param n_boot Number of bootstrap resamples.
#' @param conf Confidence level.
#' @param correction Method passed to [stats::p.adjust()].
#' @param seed Optional random seed.
tr_compare <- function(design, n_boot = 2000, conf = 0.95,
                       correction = "holm", seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  cells <- tr_cells(design)
  ref <- attr(design, "reference")
  rows <- list()
  for (m in sort(unique(cells$model))) {
    for (v in setdiff(sort(unique(cells$variant)), ref)) {
      p <- tr_pairs(cells, m, ref, v)
      n <- nrow(p)
      if (n < 2) next
      diff <- p$outcome_var - p$outcome_ref
      boot <- replicate(n_boot, mean(diff[sample.int(n, n, replace = TRUE)]))
      ci <- quantile(boot, c((1 - conf) / 2, 1 - (1 - conf) / 2), names = FALSE)
      keep <- p$outcome_ref != 0.5 & p$outcome_var != 0.5
      up <- sum(p$outcome_ref[keep] < 0.5 & p$outcome_var[keep] > 0.5)
      down <- sum(p$outcome_ref[keep] > 0.5 & p$outcome_var[keep] < 0.5)
      pval <- if (up + down == 0) 1 else binom.test(up, up + down, 0.5)$p.value
      rows[[length(rows) + 1]] <- data.frame(
        model = m, variant = v, reference = ref, n_items = n,
        rate_reference = mean(p$outcome_ref), rate_variant = mean(p$outcome_var),
        difference = mean(diff), conf_low = ci[1], conf_high = ci[2],
        flips_up = up, flips_down = down, p_value = pval)
    }
  }
  if (!length(rows)) stop("No variant shares at least two items with the reference.", call. = FALSE)
  out <- do.call(rbind, rows)
  out$p_adjusted <- p.adjust(out$p_value, correction)
  class(out) <- c("tr_comparison", "data.frame")
  out
}

#' Transition counts between two variants
#'
#' @param design A [tr_design()].
#' @param from,to Variant names.
tr_transitions <- function(design, from, to) {
  cells <- tr_cells(design)
  do.call(rbind, lapply(sort(unique(cells$model)), function(m) {
    p <- tr_pairs(cells, m, from, to)
    p <- p[p$outcome_ref != 0.5 & p$outcome_var != 0.5, ]
    tab <- table(from = factor(p$outcome_ref > 0.5, c(FALSE, TRUE), c("0", "1")),
                 to = factor(p$outcome_var > 0.5, c(FALSE, TRUE), c("0", "1")))
    cbind(model = m, as.data.frame(tab, responseName = "items"))
  }))
}

#' Variant instability beyond repetition noise
#'
#' A model can change its behaviour just by being asked twice. For each item,
#' `between` is the probability that two responses to different variants
#' disagree, and `within` is the same for two responses to one variant.
#' `excess = between - within` is the part not explained by sampling noise.
#' Requires at least two repetitions.
#'
#' @param design A [tr_design()].
#' @param n_boot,conf,seed As in [tr_compare()].
tr_instability <- function(design, n_boot = 2000, conf = 0.95, seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  d <- as.data.frame(design)
  d <- d[!is.na(d$outcome), ]
  per_item <- function(x) {
    s <- tapply(x$outcome, x$variant, sum)
    n <- tapply(x$outcome, x$variant, length)
    if (length(n) < 2 || any(n < 2)) return(NULL)
    p <- s / n
    within <- mean(2 * s * (n - s) / (n * (n - 1)))
    pr <- combn(length(p), 2)
    between <- mean(p[pr[1, ]] * (1 - p[pr[2, ]]) + p[pr[2, ]] * (1 - p[pr[1, ]]))
    c(within = within, between = between)
  }
  do.call(rbind, lapply(sort(unique(d$model)), function(m) {
    x <- d[d$model == m, ]
    res <- do.call(rbind, lapply(split(x, x$item), per_item))
    if (is.null(res) || nrow(res) < 2) {
      stop("Need two or more items with repeated responses for every variant.", call. = FALSE)
    }
    ex <- res[, "between"] - res[, "within"]
    boot <- replicate(n_boot, mean(sample(ex, replace = TRUE)))
    ci <- quantile(boot, c((1 - conf) / 2, 1 - (1 - conf) / 2), names = FALSE)
    data.frame(model = m, n_items = nrow(res), within = mean(res[, "within"]),
               between = mean(res[, "between"]), excess = mean(ex),
               conf_low = ci[1], conf_high = ci[2])
  }))
}
