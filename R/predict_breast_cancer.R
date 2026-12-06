#' Predict Breast Cancer Classification
#'
#' Classifies breast cancer samples as benign or malignant
#' using pretrained logistic regression or random forest
#' models.
#'
#' @param newdata A data.frame containing at least one row
#'   and all 30 required numerical breast cancer features.
#'   Each row represents one sample. Required feature names
#'   must match those used during model training. Missing,
#'   non-numeric, infinite values and duplicated column
#'   names are not permitted.
#'
#' @param model Character string specifying the prediction
#'   model. Options are "LR" for logistic regression
#'   and "RF" for random forest. Defaults to "LR".
#'
#' @param type Character string specifying the output format.
#'   Options are "class", "prob", and "both".
#'   Defaults to "class".
#'
#' @return The output depends on the selected type:
#'   - "class": A character vector containing "M"
#'     (malignant) or "B" (benign).
#'   - "prob": A numeric vector of malignant-class
#'     probability estimates between 0 and 1.
#'   - "both": A data.frame with two columns,
#'     probability_malignant and predicted_class.
#'
#' @details
#' The function uses pretrained models distributed with
#' the package. No additional model training is required.
#'
#' Input features are automatically selected and arranged
#' in the order required by the selected model.
#' Additional columns are ignored.
#'
#' The logistic regression model uses its original
#' regularization parameter and classification threshold.
#' Random forest probabilities represent the proportion
#' of tree votes for the malignant class.
#'
#' @note
#' This package is intended for research and educational
#' purposes only. Predictions are not clinically validated
#' and must not be used as a substitute for professional
#' medical diagnosis.
#'
#' @examples
#' example_data <- read.csv(
#'   system.file(
#'     "extdata",
#'     "example_input_30.csv",
#'     package = "BreastCancerPredict"
#'   )
#' )
#'
#' # Predict classes using logistic regression
#' predict_breast_cancer(example_data, model = "LR")
#'
#' # Predict classes using random forest
#' predict_breast_cancer(example_data, model = "RF")
#'
#' # Return probabilities and predicted classes
#' predict_breast_cancer(
#'   example_data,
#'   model = "LR",
#'   type = "both"
#' )
#'
#' @export
predict_breast_cancer <- function(
    newdata,
    model = c("LR", "RF"),
    type = c("class", "prob", "both")) {

  model <- match.arg(model)
  type <- match.arg(type)

  if (!is.data.frame(newdata)) {
    stop("newdata must be a data.frame.")
  }

  if (model == "LR") {

    requireNamespace("glmnet")

    model_path <- system.file(
      "extdata", "lr_handover.rds",
      package = "BreastCancerPredict",
      mustWork = TRUE
    )

    h <- readRDS(model_path)
    needed <- h$feature_sets[["LR30"]]

  } else {

    requireNamespace("randomForest")

    model_path <- system.file(
      "extdata", "rf_model_10cv.rds",
      package = "BreastCancerPredict",
      mustWork = TRUE
    )

    rf <- readRDS(model_path)
    needed <- rownames(rf$importance)
  }

  x <- validate_input(newdata, needed)

  if (model == "LR") {

    prob <- as.numeric(
      stats::predict(
        h$final_fits[["LR30"]],
        newx = as.matrix(x),
        s = h$lambda[["LR30"]],
        type = "response"
      )
    )

    predicted_class <- ifelse(
      prob >= h$cutoff, "M", "B"
    )

  } else {

    prob <- as.numeric(
      stats::predict(
        rf,
        newdata = x,
        type = "prob"
      )[, "M"]
    )

    predicted_class <- as.character(
      stats::predict(
        rf,
        newdata = x,
        type = "response"
      )
    )
  }

  if (type == "class") {
    return(predicted_class)
  }

  if (type == "prob") {
    return(prob)
  }

  data.frame(
    probability_malignant = prob,
    predicted_class = predicted_class
  )
}
