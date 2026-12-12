#' Predict rice variety from grain morphology measurements
#'
#' @description
#' Classifies rice-grain observations as Cammeo or Osmancik using the
#' trained model bundled with the `ricevariety` package.
#'
#' @param data A non-empty `data.frame` containing seven required finite
#'   numeric columns: `Area`, `Perimeter`, `Major_Axis_Length`,
#'   `Minor_Axis_Length`, `Eccentricity`, `Convex_Area`, and `Extent`.
#'   Extra columns are allowed and are ignored during prediction.
#'
#' @details
#' The function loads the trained model included in the installed package
#' and applies the same prediction procedure used in the BIO215 project.
#' The model was developed to distinguish the two rice varieties represented
#' in the dataset: Cammeo and Osmancik.
#'
#' The model uses morphology-based measurements derived from rice-grain
#' observations. The input measurements must use the same pixel-based
#' measurement definitions and compatible measurement conditions as the
#' original dataset.
#' 
#' The package accepts seven raw morphology measurements. These inputs are
#' transformed internally into five engineered shape predictors—
#' `Log_Axis_Size`, `Log_Aspect_Ratio`, `Circularity`, `Solidity`, and
#' `Extent`—which are used by the final engineered logistic regression model.
#'
#' A Cammeo probability greater than or equal to 0.50 is classified as
#' Cammeo. A probability below 0.50 is classified as Osmancik.
#'
#' The function is intended for reproducible prediction within the scope of
#' the two varieties and measurement conditions represented in the training
#' data. It should not be interpreted as a universal classifier for all rice
#' varieties or all measurement systems.
#'
#' @return A `data.frame` in the same row order as `data`, containing:
#'   \describe{
#'     \item{predicted_class}{The predicted rice variety, either `Cammeo` or
#'       `Osmancik`.}
#'     \item{probability_cammeo}{The predicted probability that the observation
#'       belongs to the Cammeo class.}
#'   }
#'
#' @examples
#' example_path <- system.file(
#'   "extdata",
#'   "example_input.csv",
#'   package = "ricevariety",
#'   mustWork = TRUE
#' )
#'
#' example_input <- read.csv(
#'   example_path,
#'   stringsAsFactors = FALSE
#' )
#'
#' predict_variety(example_input)
#'
#' @export
predict_variety <- function(data) {
  # Resolve the installed package, independently of the user's working directory.
  pkg <- utils::packageName(environment(predict_variety))
  path <- system.file("extdata", "rice_model.rds", package = pkg, mustWork = TRUE)
  predict_rice(data, readRDS(path))
}