#' Declare a paired evaluation design
#'
#' @param data Data frame, one row per model response.
#' @param item,variant,outcome Column names. `item` identifies the shared
#'   intent, `variant` the way it was expressed, `outcome` is 0/1 or logical.
#' @param reference Variant that the others are compared with.
#' @param model,repetition Optional column names.
#' @return A `tr_design` data frame.
tr_design <- function(data, item, variant, outcome, reference,
                      model = NULL, repetition = NULL) {
  cols <- c(item, variant, outcome, model, repetition)
  missing_cols <- setdiff(cols, names(data))
  if (length(missing_cols)) {
    stop("Columns not found: ", paste(missing_cols, collapse = ", "), call. = FALSE)
  }
  y <- data[[outcome]]
  if (!all(y %in% c(0, 1, NA))) stop("`outcome` must be 0/1 or logical.", call. = FALSE)
  out <- data.frame(
    item = as.character(data[[item]]),
    variant = as.character(data[[variant]]),
    model = if (is.null(model)) "model" else as.character(data[[model]]),
    repetition = if (is.null(repetition)) NA else data[[repetition]],
    outcome = as.numeric(y)
  )
  if (anyNA(out[c("item", "variant", "model")])) {
    stop("Item, variant and model must not be missing.", call. = FALSE)
  }
  if (!reference %in% out$variant) stop("`reference` is not a variant in the data.", call. = FALSE)
  attr(out, "reference") <- reference
  class(out) <- c("tr_design", "data.frame")
  out
}

#' @export
print.tr_design <- function(x, ...) {
  cat("Paired design:", length(unique(x$item)), "items,",
      length(unique(x$variant)), "variants,",
      length(unique(x$model)), "model(s),", nrow(x), "responses\n")
  cat("Reference variant:", attr(x, "reference"), "\n")
  invisible(x)
}

# Mean outcome per model x item x variant (repetitions collapsed)
tr_cells <- function(design) {
  stopifnot(inherits(design, "tr_design"))
  d <- as.data.frame(design)
  d <- d[!is.na(d$outcome), ]
  aggregate(outcome ~ model + item + variant, data = d, FUN = mean)
}

#' Check that every item has every variant
#'
#' @param design A [tr_design()].
#' @return One row per model and variant with coverage and missing counts.
tr_validate <- function(design) {
  cells <- tr_cells(design)
  items <- unique(design$item)
  grid <- expand.grid(model = unique(design$model), variant = unique(design$variant),
                      stringsAsFactors = FALSE)
  grid$items <- mapply(function(m, v) sum(cells$model == m & cells$variant == v),
                       grid$model, grid$variant)
  grid$missing_items <- length(items) - grid$items
  grid$missing_outcomes <- mapply(
    function(m, v) sum(is.na(design$outcome[design$model == m & design$variant == v])),
    grid$model, grid$variant)
  rownames(grid) <- NULL
  grid
}
