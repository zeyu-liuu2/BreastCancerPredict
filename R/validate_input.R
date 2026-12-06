# Validate prediction input
validate_input <- function(newdata, needed) {

  # Check input format
  if (!is.data.frame(newdata)) {
    stop("newdata must be a data.frame.",
         call. = FALSE)
  }

  # Check number of samples
  if (nrow(newdata) == 0) {
    stop("Input must contain at least one sample.",
         call. = FALSE)
  }

  # Check duplicated column names
  if (anyDuplicated(names(newdata)) > 0) {
    stop("Input contains duplicated column names.",
         call. = FALSE)
  }

  # Check required features
  missing_cols <- setdiff(needed, names(newdata))

  if (length(missing_cols) > 0) {
    stop(
      "Missing required features: ",
      paste(missing_cols, collapse = ", "),
      call. = FALSE
    )
  }

  # Select features in the correct order
  x <- newdata[, needed, drop = FALSE]

  # Check numeric data types
  numeric_cols <- vapply(
    x,
    function(col) {
      is.numeric(col) &&
        !is.complex(col) &&
        is.null(dim(col))
    },
    logical(1)
  )

  if (!all(numeric_cols)) {
    stop(
      "Non-numeric features: ",
      paste(names(x)[!numeric_cols], collapse = ", "),
      call. = FALSE
    )
  }

  # Check missing values
  if (anyNA(x)) {
    stop("Input contains missing values.",
         call. = FALSE)
  }

  # Check infinite values
  if (any(!is.finite(as.matrix(x)))) {
    stop("Input contains infinite values.",
         call. = FALSE)
  }

  return(x)
}
