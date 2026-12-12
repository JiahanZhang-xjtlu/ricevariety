#' Predict rice variety from grain measurements
#'
#' @param data A nonempty data.frame with finite numeric columns Area, Perimeter,
#'   Major_Axis_Length, Minor_Axis_Length, Eccentricity, Convex_Area and Extent.
#'   Extra columns are ignored. Use pixel-based area and length measurements.
#' @return A data.frame in input order containing predicted_class (Cammeo or
#'   Osmancik) and probability_cammeo. Probabilities >= 0.50 map to Cammeo.
#' @export
predict_variety <- function(data) {
  # Resolve the installed package, independently of the user's working directory.
  pkg <- utils::packageName(environment(predict_variety))
  path <- system.file("extdata", "rice_model.rds", package = pkg, mustWork = TRUE)
  predict_rice(data, readRDS(path))
}
