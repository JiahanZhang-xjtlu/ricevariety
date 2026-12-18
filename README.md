ricevariety
================

- [ricevariety](#ricevariety)
  - [Overview](#overview)
  - [Dataset](#dataset)
  - [Installation](#installation)
  - [Basic usage](#basic-usage)
  - [Function documentation](#function-documentation)
  - [Model performance](#model-performance)
  - [Model interpretation](#model-interpretation)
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

The `ricevariety` R package provides a reproducible bioinformatics
workflow for classifying biological phenotype observations from
rice-grain morphology measurements.

The project formulates rice-variety identification as a biological data
classification problem. It combines structured phenotype data,
machine-learning prediction, model interpretation, and reproducible
software implementation.

The package provides a documented prediction function and uses the same
trained model as the BIO215 Shiny application.

## Dataset

The package is based on the Rice Dataset Cammeo and Osmancik obtained
from Kaggle.

The dataset contains 3,810 observations and 8 variables. Each
observation represents one individual rice grain. Seven variables are
raw numerical morphology measurements used as model input, and `Class`
is the target variable used for classification.

The target variable is `Class`, which contains two possible biological
classes:

- `Cammeo`
- `Osmancik`

The package accepts the following seven raw numerical input
measurements:

| Feature | Description | Type | Measurement scale |
|:---|:---|:---|:---|
| `Area` | Area of the rice grain | Numeric | Pixel area |
| `Perimeter` | Boundary length of the rice grain | Numeric | Pixel length |
| `Major_Axis_Length` | Length of the fitted major axis | Numeric | Pixel length |
| `Minor_Axis_Length` | Length of the fitted minor axis | Numeric | Pixel length |
| `Eccentricity` | Eccentricity of the fitted ellipse | Numeric | Unitless |
| `Convex_Area` | Area of the grain convex hull | Numeric | Pixel area |
| `Extent` | Grain area divided by bounding-box area | Numeric | Unitless |

The package accepts seven raw morphology measurements. These inputs are
transformed internally into five engineered shape
predictors—Log_Axis_Size, Log_Aspect_Ratio, Circularity, Solidity, and
Extent—which are used by the final engineered logistic regression model.

For prediction, the input data must contain all seven feature columns
with exactly the same column names. All seven values must be finite
numeric measurements. The target column `Class` is not required when
using `predict_variety()`, because the function predicts the class for
new observations.

The prediction output contains the predicted class and the estimated
probability of the Cammeo class. A Cammeo probability greater than or
equal to 0.50 is classified as `Cammeo`; a probability below 0.50 is
classified as `Osmancik`.

The dataset used in this project is available from
[Kaggle](https://www.kaggle.com/datasets/muratkokludataset/rice-dataset-commeo-and-osmancik).

## Installation

Install the development version of the package from the public GitHub
repository:

``` r
install.packages("remotes")
remotes::install_github("JiahanZhang-xjtlu/ricevariety", upgrade = FALSE)
```

After installation, load the package with:

``` r
library(ricevariety)
```

The public GitHub repository is:

<https://github.com/JiahanZhang-xjtlu/ricevariety>

## Basic usage

The package includes an example input file that can be used to test the
prediction function:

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

The function returns one prediction for each input row.

The `predicted_class` column contains the final classification:

- `Cammeo` if the Cammeo probability is greater than or equal to 0.50;
- `Osmancik` if the Cammeo probability is below 0.50.

The `probability_cammeo` column reports the estimated probability of the
Cammeo class. It is a probability estimate, not a guarantee of
biological identity.

## Function documentation

The main exported function is:

``` r
predict_variety(data)
```

The input must be a non-empty `data.frame` containing these seven
required numeric columns:

``` text
Area
Perimeter
Major_Axis_Length
Minor_Axis_Length
Eccentricity
Convex_Area
Extent
```

Extra columns are allowed and are ignored. Missing columns, non-numeric
values, missing values, and invalid geometric measurements produce an
error.

The output is a `data.frame` with the same row order as the input:

- `predicted_class`: predicted `Cammeo` or `Osmancik` label;
- `probability_cammeo`: estimated probability of the `Cammeo` class.

For the complete function documentation, run:

``` r
help("predict_variety", package = "ricevariety")
```
## Consistency with the Shiny Application

The Shiny application and the ricevariety R package use the same
trained model (`rice_model.rds`) and underlying prediction function
(`predict_rice()`). The R package exposes `predict_variety()` as a
wrapper that automatically loads the bundled model and calls
`predict_rice()` internally. This design simplifies the prediction
interface while preserving the same input validation, feature
engineering and prediction logic. Integration testing confirmed
identical predicted classes across all 3,810 observations.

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

AUROC and AUPRC describe the model’s ability to distinguish the two
classes across different probability thresholds. Accuracy describes the
proportion of correctly classified observations, while the F1 score
summarizes the balance between precision and sensitivity.

These results indicate good discrimination on the held-out test data.
They should be interpreted within the scope of this dataset and its
measurement conditions.

## Model interpretation

Permutation importance and SHAP analysis were used to interpret how
morphology-based features contributed to predictions.

The model uses engineered morphology features related to grain size,
axis dimensions, aspect ratio, circularity, solidity, and bounding-box
extent. These features describe observable biological phenotype
differences between the two classes.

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

This model was developed to distinguish only the two classes represented
in the dataset: Cammeo and Osmancik. It should not be interpreted as a
universal classifier for all rice varieties.

The input variables are morphology measurements derived from grain
observations. Prediction performance may change when measurements are
obtained using different imaging protocols, instruments, preprocessing
procedures, or sampling conditions.

The model has been evaluated using the available dataset but requires
external validation on independently collected observations before being
applied in a new biological setting.

The package provides computational predictions and should be used as an
analytical support tool rather than as a replacement for biological or
taxonomic verification.

Future work could include external validation, additional varieties,
probability calibration, broader feature engineering, and testing on
independently collected biological data.

## Related project links

- GitHub R package: <https://github.com/JiahanZhang-xjtlu/ricevariety>
- Shiny application:
  <https://bio215-luo.shinyapps.io/bio215-rice-classifier/>

## License

This package was developed for the BIO215 Capstone Project.
