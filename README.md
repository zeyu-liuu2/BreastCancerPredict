
# BreastCancerPredict

**A reproducible R package for breast cancer classification using
machine learning.**

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Language](https://img.shields.io/badge/language-R-276DC3)

## Overview

BreastCancerPredict is an R package developed as part of the BIO215
Capstone Project. It provides a reproducible interface for breast cancer
classification using pretrained Logistic Regression (LR) and Random
Forest (RF) models.

The package accepts a data frame containing 30 numerical breast cancer
features and predicts whether each sample is malignant (M) or benign
(B).

No additional model training is required.

The package is designed for research and educational purposes only.

## Key Features

- Pretrained Logistic Regression and Random Forest models.
- Batch prediction for multiple samples.
- Automatic feature selection and ordering.
- Comprehensive input validation.
- Classification and malignant-class probability outputs.
- Built-in example data.
- Documented prediction function.
- Automated unit tests.

## Installation

Install the package directly from GitHub:

``` r
install.packages("remotes")

remotes::install_github(
  "zeyu-liuu2/BreastCancerPredict"
)
```

Load the package:

``` r
library(BreastCancerPredict)
```

## Quick Start

### 1. Load Example Data

The package includes five example samples containing all 30 required
features.

``` r
example_data <- read.csv(
  system.file(
    "extdata",
    "example_input_30.csv",
    package = "BreastCancerPredict",
    mustWork = TRUE
  )
)

dim(example_data)
head(example_data)
```

Each row represents one sample, and each column represents a numerical
feature.

### 2. Logistic Regression Prediction

``` r
predict_breast_cancer(
  example_data,
  model = "LR"
)
```

Expected output:

``` text
[1] "M" "M" "M" "B" "B"
```

### 3. Random Forest Prediction

``` r
predict_breast_cancer(
  example_data,
  model = "RF"
)
```

Expected output:

``` text
[1] "M" "M" "M" "B" "B"
```

### 4. Classification and Probability Outputs

``` r
predict_breast_cancer(
  example_data,
  model = "LR",
  type = "both"
)
```

Example output:

| Sample | Probability of malignancy | Predicted class |
|--------|--------------------------:|:---------------:|
| 1      |                0.98734576 |        M        |
| 2      |                0.50815813 |        M        |
| 3      |                0.99978899 |        M        |
| 4      |                0.01273446 |        B        |
| 5      |                0.02939692 |        B        |

M = Malignant; B = Benign.

### 5. Predict Using Your Own CSV File

Prepare a CSV file containing all 30 required numerical features.

``` r
my_data <- read.csv(
  "your_input.csv",
  check.names = FALSE
)

results <- predict_breast_cancer(
  my_data,
  model = "RF",
  type = "both"
)

write.csv(
  results,
  "prediction_results.csv",
  row.names = FALSE
)
```

## Function Reference

### predict_breast_cancer()

| Argument | Description | Default |
|----|----|----|
| `newdata` | A data.frame containing the required 30 numerical features | Required |
| `model` | `"LR"` or `"RF"` | `"LR"` |
| `type` | `"class"`, `"prob"`, or `"both"` | `"class"` |

Output types:

- `class`: Character vector of predicted M/B labels.
- `prob`: Numeric vector of malignant-class probability estimates.
- `both`: Data frame containing probabilities and predicted classes.

Input requirements:

- At least one sample must be provided.
- All required feature names must be present.
- Required features must contain numerical values.
- Missing values, infinite values and duplicated column names are not
  permitted.
- Additional columns are ignored.

The required feature names can be obtained using:

``` r
names(example_data)
```

For detailed documentation:

``` r
?predict_breast_cancer
```

## Model Performance

The two pretrained models were developed and evaluated by the BIO215
project team.

The Random Forest model distributed with this package corresponds to the
selected 10-fold cross-validation model.

### Performance Summary

| Metric      | Logistic Regression | Random Forest |
|-------------|--------------------:|--------------:|
| Accuracy    |              0.9823 |        0.9646 |
| AUROC       |              0.9983 |        0.9977 |
| AUPRC       |              0.9734 |        0.9963 |
| Precision   |              0.9762 |        0.9524 |
| Sensitivity |              0.9762 |        0.9524 |
| Specificity |              0.9859 |        0.9718 |
| F1-score    |              0.9762 |        0.9524 |

These values are reported from the original model evaluation records
supplied by the project team. Differences in evaluation procedures,
particularly precision-recall area calculations, should be considered
when comparing the models.

### Receiver Operating Characteristic Curve

<figure>
<img src="man/figures/rf_roc_10fold.png"
alt="ROC curve of the Random Forest model" />
<figcaption aria-hidden="true">ROC curve of the Random Forest
model</figcaption>
</figure>

### Precision-Recall Curve

<figure>
<img src="man/figures/rf_prc_10fold.png"
alt="Precision-recall curve of the Random Forest model" />
<figcaption aria-hidden="true">Precision-recall curve of the Random
Forest model</figcaption>
</figure>

### Feature Importance

<figure>
<img src="man/figures/rf_feature_importance_10fold.png"
alt="Random Forest feature importance" />
<figcaption aria-hidden="true">Random Forest feature
importance</figcaption>
</figure>

### SHAP Analysis

<figure>
<img src="man/figures/rf_shap_10fold.png"
alt="SHAP analysis of the Random Forest model" />
<figcaption aria-hidden="true">SHAP analysis of the Random Forest
model</figcaption>
</figure>

### Cross-Validation Performance

<figure>
<img src="man/figures/rf_cv_variation_10fold.png"
alt="Random Forest cross-validation variation" />
<figcaption aria-hidden="true">Random Forest cross-validation
variation</figcaption>
</figure>

## Reproducibility and Testing

The package includes automated unit tests covering:

- Reproduction of original model predictions.
- Classification and probability outputs.
- Missing and invalid input values.
- Missing and duplicated features.
- Input column ordering.
- Single-sample and batch predictions.

The development test suite passed 40 assertions with no failures,
skipped tests or test-level warnings.

Developers can run the tests from the package source directory using:

``` r
devtools::test()
```

## Companion Shiny Application

A web-based interface is available through the companion Shiny
application developed by the project team:

[Breast Cancer Prediction Shiny
App](https://yutongliu.shinyapps.io/bio215-breast-cancer/)

The R package provides a programmatic interface for reproducible
analysis, while the Shiny application provides a browser-based
interface.

### Cross-platform Prediction Consistency

To verify reproducibility across software platforms, the same five
example samples were evaluated using both the R package and the
companion Shiny application.

Both the Logistic Regression (LR30) and Random Forest (10-fold) models
produced identical classification results and matching malignant-class
probability estimates within numerical precision.

| Validation item             | Result       |
|-----------------------------|--------------|
| LR classification agreement | 5/5 (100%)   |
| RF classification agreement | 5/5 (100%)   |
| LR probability agreement    | 5/5 (100%)   |
| RF probability agreement    | 5/5 (100%)   |
| Automated test assertions   | 40/40 passed |
| R CMD check errors          | 0            |
| R CMD check warnings        | 0            |
| R CMD check notes           | 0            |

These results demonstrate the reproducibility of predictions across the
two software interfaces for the supplied example dataset. They do not
represent independent clinical validation or overall model accuracy.

## Limitations

The models were developed using a specific breast cancer dataset. Their
performance may not generalize to other populations, measurement
platforms or independent clinical datasets.

Predicted probabilities, including Random Forest vote proportions,
should not be interpreted as clinically calibrated individual risk
estimates.

The package is intended for educational and research purposes and must
not be used as a substitute for professional medical diagnosis.

## Acknowledgements

This package was developed as part of the BIO215 Capstone Project.

The pretrained models, evaluation results and interpretation figures
were contributed by the project team.

## License

The software code is distributed under the MIT License. See the LICENSE
file for details.

The original dataset and associated materials remain subject to their
respective licensing terms.
