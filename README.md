ricevariety
================

- [ricevariety](#ricevariety)
  - [Overview](#overview)
  - [Dataset](#dataset)
  - [Installation](#installation)
  - [Basic usage](#basic-usage)
  - [Function documentation](#function-documentation)
  - [Model performance](#model-performance)
  - [Analysis workflow](#analysis-workflow)
  - [ROC and precision-recall curves](#roc-and-precision-recall-curves)
  - [Feature importance and SHAP
    interpretation](#feature-importance-and-shap-interpretation)
  - [Reproducibility](#reproducibility)
  - [Limitations](#limitations)
  - [Related project links](#related-project-links)
  - [License](#license)

# ricevariety

## Overview

The `ricevariety` R package provides a reproducible machine-learning
prediction function for distinguishing two rice varieties, `Cammeo` and
`Osmancik`, from grain morphology measurements.

This project is an agricultural bioinformatics and computational biology
application. The model uses biological phenotype measurements derived
from rice grains and provides a reproducible classification workflow
that can be used from R.

The package implements the same trained model used by the BIO215 Shiny
application.

## Dataset

The dataset contains 3,810 rice-grain observations and seven numeric
input features:

- `Area`
- `Perimeter`
- `Major_Axis_Length`
- `Minor_Axis_Length`
- `Eccentricity`
- `Convex_Area`
- `Extent`

The target variable is `Class`, with two possible labels:

- `Cammeo`
- `Osmancik`

The dataset is available from
[Kaggle](https://www.kaggle.com/datasets/muratkokludataset/rice-dataset-commeo-and-osmancik)
and the [UCI Machine Learning
Repository](https://archive.ics.uci.edu/dataset/545/rice).

## Installation

``` r
install.packages("remotes")
remotes::install_github("JiahanZhang-xjtlu/ricevariety")
```

The public GitHub repository is:

<https://github.com/JiahanZhang-xjtu/ricevariety>

## Basic usage

``` r
library(ricevariety)

example_path <- system.file(
  "extdata",
  "example_input.csv",
  package = "ricevariety",
  mustWork = TRUE
)

example_input <- read.csv(
  example_path,
  stringsAsFactors = FALSE
)

prediction <- predict_variety(example_input)
prediction
```

    ##   predicted_class probability_cammeo
    ## 1          Cammeo          0.9999407
    ## 2        Osmancik          0.3955581

The function returns the predicted class and the estimated probability
of the `Cammeo` class.

## Function documentation

The main exported function is:

``` r
predict_variety(data)
```

`data` must be a non-empty `data.frame` containing the seven required
numeric feature columns. Extra columns are ignored.

The output contains:

- `predicted_class`: predicted `Cammeo` or `Osmancik` label;
- `probability_cammeo`: predicted probability of the `Cammeo` class.

``` r
help("predict_variety", package = "ricevariety")
```

## Model performance

The model was evaluated on an independent held-out test set containing
762 observations.

| Metric      | Test estimate |
|:------------|--------------:|
| AUROC       |        0.9724 |
| AUPRC/AP    |        0.9632 |
| Accuracy    |        0.9042 |
| Precision   |        0.8991 |
| Sensitivity |        0.8742 |
| Specificity |        0.9266 |
| F1 score    |        0.8865 |

These results indicate good discrimination on the held-out test data.
They should be interpreted within the scope of this dataset and its
measurement conditions.

## Analysis workflow

The workflow included data preparation, model training,
cross-validation, independent testing, performance evaluation, feature
importance analysis, and SHAP-based interpretation.

<figure>
<img src="inst/extdata/figures/figure_1_workflow.png"
alt="Analysis workflow" />
<figcaption aria-hidden="true">Analysis workflow</figcaption>
</figure>

## ROC and precision-recall curves

<figure>
<img src="inst/extdata/figures/figure_2_roc_pr.png"
alt="ROC and precision-recall curves" />
<figcaption aria-hidden="true">ROC and precision-recall
curves</figcaption>
</figure>

## Feature importance and SHAP interpretation

Feature importance and SHAP analyses were used to examine how grain
morphology measurements contributed to model predictions.

<figure>
<img src="inst/extdata/figures/figure_3_importance_shap.png"
alt="Feature importance and SHAP analysis" />
<figcaption aria-hidden="true">Feature importance and SHAP
analysis</figcaption>
</figure>

## Reproducibility

The package bundles the trained model and example data under
`inst/extdata/`. The prediction function loads the installed model
automatically, so users do not need to provide a local model path.

The package is designed to produce the same predictions as the original
BIO215 Part 1 model and the corresponding Shiny application.

## Limitations

This model was developed for distinguishing the two varieties
represented in the dataset. It should not be interpreted as a universal
rice-variety classifier.

Performance may change when the model is applied to measurements,
laboratories, or rice varieties outside the original data distribution.

Future work could include external validation, additional rice
varieties, probability calibration, broader feature engineering, and
testing on independently collected data.

## Related project links

- GitHub R package: <https://github.com/JiahanZhang-xjtu/ricevariety>
- Shiny application: `TO_BE_ADDED`

## License

This package was developed for the BIO215 Capstone Project.
