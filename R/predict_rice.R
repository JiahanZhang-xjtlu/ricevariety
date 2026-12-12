# Shared inference code for the Shiny app and the R package.
rice_feature_columns <- function() {
  c("Area", "Perimeter", "Major_Axis_Length", "Minor_Axis_Length",
    "Eccentricity", "Convex_Area", "Extent")
}

# The saved model selects one representation. Its five shape predictors describe
# axis size, elongation, contour compactness, convex-hull fill and bounding-box fill.
# Eccentricity belongs to the common input schema and the raw candidate models.
rice_features <- function(data, feature_set) {
  switch(feature_set,
    length = data["Major_Axis_Length"],
    axes = data[c("Major_Axis_Length", "Minor_Axis_Length")],
    raw = data[rice_feature_columns()],
    shape = data.frame(
      Log_Axis_Size = (log(data$Major_Axis_Length) + log(data$Minor_Axis_Length)) / 2,
      Log_Aspect_Ratio = log(data$Major_Axis_Length / data$Minor_Axis_Length),
      Circularity = (4 * pi * data$Area / data$Perimeter) / data$Perimeter,
      Solidity = data$Area / data$Convex_Area,
      Extent = data$Extent
    ),
    stop("Unknown feature set: ", feature_set, call. = FALSE)
  )
}

# data must contain the seven named numeric measurements. Extra columns are ignored.
# model is the object read from rice_model.rds. The output preserves input row order.
predict_rice <- function(data, model) {
  if (!is.data.frame(data) || nrow(data) == 0L || anyDuplicated(names(data))) {
    stop("Provide a nonempty data.frame with unique column names.", call. = FALSE)
  }
  required <- rice_feature_columns()
  absent <- setdiff(required, names(data))
  if (length(absent)) {
    stop("Missing columns: ", paste(absent, collapse = ", "), call. = FALSE)
  }
  valid <- vapply(data[required], function(x) {
    is.numeric(x) && !is.complex(x) && is.null(dim(x)) && all(is.finite(x))
  }, logical(1))
  if (!all(valid)) {
    stop("Expected finite numeric values in: ",
         paste(names(valid)[!valid], collapse = ", "), call. = FALSE)
  }
  sizes <- c("Area", "Perimeter", "Major_Axis_Length", "Minor_Axis_Length", "Convex_Area")
  if (any(as.matrix(data[sizes]) <= 0)) {
    stop("Area, perimeter and axis measurements must be positive.", call. = FALSE)
  }
  if (any(data$Minor_Axis_Length > data$Major_Axis_Length |
          data$Area > data$Convex_Area |
          data$Extent <= 0 | data$Extent > 1 |
          data$Eccentricity < 0 | data$Eccentricity >= 1)) {
    stop("Check axis order, convex area, extent and eccentricity.", call. = FALSE)
  }
  features <- rice_features(data, model$feature_set)
  if (any(!is.finite(as.matrix(features)))) {
    stop("Measurements yield nonfinite model features.", call. = FALSE)
  }
  # The binomial response was coded 1 for Cammeo. Apply the saved cutoff once.
  probability <- unname(stats::predict(model$fit, newdata = features, type = "response"))
  data.frame(
    predicted_class = ifelse(probability >= model$threshold, "Cammeo", "Osmancik"),
    probability_cammeo = probability,
    stringsAsFactors = FALSE
  )
}
