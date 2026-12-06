# Helper function: load the packaged example data
read_example <- function() {
  read.csv(
    system.file(
      "extdata",
      "example_input_30.csv",
      package = "BreastCancerPredict",
      mustWork = TRUE
    )
  )
}


# 1. Logistic regression reproducibility
test_that("LR reproduces the original predictions", {

  x <- read_example()

  expected <- read.csv(
    system.file(
      "extdata",
      "example_expected_output.csv",
      package = "BreastCancerPredict",
      mustWork = TRUE
    )
  )

  result <- predict_breast_cancer(
    x, model = "LR", type = "both"
  )

  expect_equal(
    result, expected, tolerance = 1e-6
  )
})


# 2. Random forest reproducibility
test_that("RF reproduces the original predictions", {

  x <- read_example()

  expected <- data.frame(
    probability_malignant = c(
      0.860, 0.640, 1.000, 0.000, 0.006
    ),
    predicted_class = c("M", "M", "M", "B", "B")
  )

  result <- predict_breast_cancer(
    x, model = "RF", type = "both"
  )

  expect_equal(
    result, expected, tolerance = 1e-6
  )
})


# 3. Default classification output
test_that("Default output contains valid classes", {

  x <- read_example()

  result <- predict_breast_cancer(x)

  expect_type(result, "character")
  expect_length(result, nrow(x))
  expect_true(all(result %in% c("M", "B")))

  expect_identical(
    result,
    predict_breast_cancer(
      x, model = "LR", type = "class"
    )
  )
})


# 4. Probability output
test_that("Both models return valid probabilities", {

  x <- read_example()

  for (m in c("LR", "RF")) {

    result <- predict_breast_cancer(
      x, model = m, type = "prob"
    )

    expect_type(result, "double")
    expect_length(result, nrow(x))
    expect_true(all(is.finite(result)))
    expect_true(all(result >= 0 & result <= 1))
  }
})


# 5. Combined output
test_that("Combined output has the correct structure", {

  x <- read_example()

  for (m in c("LR", "RF")) {

    result <- predict_breast_cancer(
      x, model = m, type = "both"
    )

    expect_s3_class(result, "data.frame")
    expect_equal(nrow(result), nrow(x))

    expect_named(
      result,
      c("probability_malignant", "predicted_class")
    )
  }
})


# 6. Missing required features
test_that("Missing features are rejected", {

  x <- read_example()
  x <- x[, -1, drop = FALSE]

  expect_error(
    predict_breast_cancer(x),
    "Missing required features"
  )
})


# 7. Missing values
test_that("Missing values are rejected", {

  x <- read_example()
  x[1, 1] <- NA

  expect_error(
    predict_breast_cancer(x),
    "Input contains missing values"
  )
})


# 8. Non-numeric features
test_that("Non-numeric features are rejected", {

  x <- read_example()
  x[[1]] <- as.character(x[[1]])
  x[1, 1] <- "abc"

  expect_error(
    predict_breast_cancer(x),
    "Non-numeric features"
  )
})


# 9. Infinite values
test_that("Infinite values are rejected", {

  x <- read_example()
  x[1, 1] <- Inf

  expect_error(
    predict_breast_cancer(x, model = "RF"),
    "Input contains infinite values"
  )
})


# 10. Empty input
test_that("Empty input is rejected", {

  x <- read_example()
  x <- x[0, , drop = FALSE]

  expect_error(
    predict_breast_cancer(x),
    "Input must contain at least one sample"
  )
})


# 11. Incorrect input format
test_that("Invalid input formats are rejected", {

  expect_error(
    predict_breast_cancer(c(1, 2, 3)),
    "newdata must be a data.frame"
  )

  expect_error(
    predict_breast_cancer(matrix(1:30, nrow = 1)),
    "newdata must be a data.frame"
  )
})


# 12. Duplicated feature names
test_that("Duplicated column names are rejected", {

  x <- read_example()
  names(x)[2] <- names(x)[1]

  expect_error(
    predict_breast_cancer(x),
    "Input contains duplicated column names"
  )
})


# 13. Reordered features
test_that("Feature order does not affect predictions", {

  x <- read_example()
  reordered <- x[, rev(names(x)), drop = FALSE]

  for (m in c("LR", "RF")) {

    expect_equal(
      predict_breast_cancer(
        x, model = m, type = "both"
      ),
      predict_breast_cancer(
        reordered, model = m, type = "both"
      )
    )
  }
})


# 14. Additional columns
test_that("Additional columns are ignored", {

  x <- read_example()
  extra <- x
  extra$sample_id <- seq_len(nrow(extra))

  for (m in c("LR", "RF")) {

    expect_equal(
      predict_breast_cancer(
        x, model = m, type = "both"
      ),
      predict_breast_cancer(
        extra, model = m, type = "both"
      )
    )
  }
})


# 15. Invalid model and output options
test_that("Invalid arguments are rejected", {

  x <- read_example()

  expect_error(
    predict_breast_cancer(x, model = "SVM")
  )

  expect_error(
    predict_breast_cancer(x, type = "invalid")
  )
})


# 16. Single-sample prediction
test_that("Both models support single-sample prediction", {

  x <- read_example()
  x <- x[1, , drop = FALSE]

  for (m in c("LR", "RF")) {

    result <- predict_breast_cancer(
      x, model = m, type = "both"
    )

    expect_equal(nrow(result), 1L)
    expect_true(result$predicted_class %in% c("M", "B"))
    expect_true(is.finite(result$probability_malignant))
  }
})
