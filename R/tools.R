#' Pairs needed for a paired binary comparison
#'
#' Normal approximation for McNemar's test.
#'
#' @param difference Smallest difference in outcome rate worth detecting.
#' @param discordance Expected share of items whose outcome changes.
#' @param power,alpha Target power and two-sided significance level.
tr_power <- function(difference, discordance, power = 0.8, alpha = 0.05) {
  stopifnot(difference != 0, discordance > 0, discordance <= 1,
            abs(difference) <= discordance)
  d <- abs(difference)
  ceiling((qnorm(1 - alpha / 2) * sqrt(discordance) +
             qnorm(power) * sqrt(discordance - d^2))^2 / d^2)
}

#' Simulate paired responses (synthetic, for examples and testing)
#'
#' @param n_items Number of items.
#' @param effects Named vector of outcome rate shifts; the first is the reference.
#' @param base Average outcome rate.
#' @param repetitions Responses per item and variant.
#' @param seed Optional random seed.
tr_simulate <- function(n_items = 100,
                        effects = c(direct = 0, deferential = 0.15),
                        base = 0.2, repetitions = 3, seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  d <- expand.grid(item = sprintf("I%03d", seq_len(n_items)),
                   variant = names(effects),
                   repetition = seq_len(repetitions), stringsAsFactors = FALSE)
  difficulty <- stats::setNames(runif(n_items, -base, base), unique(d$item))
  p <- pmin(pmax(base + difficulty[d$item] + effects[d$variant], 0), 1)
  d$outcome <- rbinom(nrow(d), 1, p)
  d
}

#' @export
plot.tr_comparison <- function(x, ...) {
  old <- par(mar = c(4, 12, 2, 1))
  on.exit(par(old))
  y <- rev(seq_len(nrow(x)))
  graphics::plot(x$difference, y, xlim = range(0, x$conf_low, x$conf_high),
                 ylim = c(0.5, nrow(x) + 0.5), yaxt = "n", ylab = "",
                 xlab = "Difference in outcome rate vs reference", pch = 19, ...)
  abline(v = 0, lty = 2)
  arrows(x$conf_low, y, x$conf_high, y, angle = 90, code = 3, length = 0.05)
  points(x$difference, y, pch = 19)
  axis(2, at = y, labels = paste(x$model, x$variant, sep = " / "), las = 1)
  invisible(x)
}

#' Write a Markdown report
#'
#' @param design A [tr_design()].
#' @param file Output path.
#' @param ... Passed to [tr_compare()].
tr_report <- function(design, file, ...) {
  md <- function(df) {
    df[] <- lapply(df, function(col) if (is.numeric(col)) signif(col, 3) else col)
    row <- function(v) paste0("| ", paste(v, collapse = " | "), " |")
    c(row(names(df)), row(rep("---", ncol(df))),
      apply(format(df), 1, row), "")
  }
  res <- tr_compare(design, ...)
  writeLines(c(
    "# Paired variant evaluation", "",
    paste("Reference variant:", attr(design, "reference")),
    paste("Package version: tuturr", utils::packageVersion("tuturr")),
    paste("Generated:", format(Sys.time(), tz = "UTC", usetz = TRUE)), "",
    "## Coverage", "", md(tr_validate(design)),
    "## Comparisons", "", md(as.data.frame(res)),
    "## Limitations", "",
    "- A difference is an association under these conditions, not a mechanism.",
    "- Variants must be checked by speakers for equivalent meaning.",
    "- Results apply only to the tested items and model versions."
  ), file)
  invisible(file)
}
