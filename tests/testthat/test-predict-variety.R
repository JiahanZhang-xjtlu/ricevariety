# ============================================================
# Tests for predict_variety()
# ============================================================


# ------------------------------------------------------------
# 1. Load the example input and reference output
# ------------------------------------------------------------

example_input_path <- system.file(
  "extdata",
  "example_input.csv",
  package = "ricevariety",
  mustWork = TRUE
)

example_reference_path <- system.file(
  "extdata",
  "example_predictions.csv",
  package = "ricevariety",
  mustWork = TRUE
)

example_input <- read.csv(
  example_input_path,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

example_reference <- read.csv(
  example_reference_path,
  stringsAsFactors = FALSE,
  check.names = FALSE
)


# ------------------------------------------------------------
# 2. Test normal prediction
# ------------------------------------------------------------

test_that(
  "predict_variety returns a data.frame",
  {
    result <- predict_variety(example_input)
    
    expect_s3_class(result, "data.frame")
    expect_equal(nrow(result), nrow(example_input))
  }
)


# ------------------------------------------------------------
# 3. Test output columns
# ------------------------------------------------------------

test_that(
  "predict_variety returns the required output columns",
  {
    result <- predict_variety(example_input)
    
    expect_named(
      result,
      c("predicted_class", "probability_cammeo")
    )
  }
)


# ------------------------------------------------------------
# 4. Test predicted classes
# ------------------------------------------------------------

test_that(
  "predicted classes match the Part 1 reference output",
  {
    result <- predict_variety(example_input)
    
    expect_identical(
      as.character(result$predicted_class),
      as.character(example_reference$predicted_class)
    )
  }
)


# ------------------------------------------------------------
# 5. Test predicted probabilities
# ------------------------------------------------------------

test_that(
  "predicted probabilities match the Part 1 reference output",
  {
    result <- predict_variety(example_input)
    
    expect_equal(
      result$probability_cammeo,
      example_reference$probability_cammeo,
      tolerance = 1e-10
    )
  }
)


# ------------------------------------------------------------
# 6. Test output values
# ------------------------------------------------------------

test_that(
  "predicted classes are valid class labels",
  {
    result <- predict_variety(example_input)
    
    expect_true(
      all(
        result$predicted_class %in% c(
          "Cammeo",
          "Osmancik"
        )
      )
    )
  }
)


test_that(
  "predicted probabilities are valid probabilities",
  {
    result <- predict_variety(example_input)
    
    expect_type(
      result$probability_cammeo,
      "double"
    )
    
    expect_true(
      all(
        is.finite(result$probability_cammeo)
      )
    )
    
    expect_true(
      all(
        result$probability_cammeo >= 0 &
          result$probability_cammeo <= 1
      )
    )
  }
)


# ------------------------------------------------------------
# 7. Test extra columns
# ------------------------------------------------------------

test_that(
  "extra columns are ignored",
  {
    input_with_extra_column <- example_input
    
    input_with_extra_column$extra_note <- "additional information"
    
    result_original <- predict_variety(
      example_input
    )
    
    result_extra <- predict_variety(
      input_with_extra_column
    )
    
    expect_equal(
      result_extra,
      result_original,
      tolerance = 1e-10
    )
  }
)


# ------------------------------------------------------------
# 8. Test missing required columns
# ------------------------------------------------------------

test_that(
  "missing required columns produce an error",
  {
    input_missing_column <- example_input
    
    input_missing_column$Extent <- NULL
    
    expect_error(
      predict_variety(input_missing_column),
      "Missing columns"
    )
  }
)


# ------------------------------------------------------------
# 9. Test non-numeric columns
# ------------------------------------------------------------

test_that(
  "non-numeric feature columns produce an error",
  {
    input_non_numeric <- example_input
    
    input_non_numeric$Area <- as.character(
      input_non_numeric$Area
    )
    
    expect_error(
      predict_variety(input_non_numeric),
      "Expected finite numeric values"
    )
  }
)


# ------------------------------------------------------------
# 10. Test missing values
# ------------------------------------------------------------

test_that(
  "missing values produce an error",
  {
    input_with_na <- example_input
    
    input_with_na$Area[1] <- NA_real_
    
    expect_error(
      predict_variety(input_with_na),
      "Expected finite numeric values"
    )
  }
)


# ------------------------------------------------------------
# 11. Test empty data
# ------------------------------------------------------------

test_that(
  "empty data produces an error",
  {
    empty_input <- example_input[0, ]
    
    expect_error(
      predict_variety(empty_input),
      "nonempty data.frame"
    )
  }
)


# ------------------------------------------------------------
# 12. Test invalid axis order
# ------------------------------------------------------------

test_that(
  "invalid axis order produces an error",
  {
    invalid_axis_input <- example_input
    
    invalid_axis_input$Minor_Axis_Length[1] <-
      invalid_axis_input$Major_Axis_Length[1]
    
    invalid_axis_input$Minor_Axis_Length[1] <-
      invalid_axis_input$Major_Axis_Length[1] + 1
    
    expect_error(
      predict_variety(invalid_axis_input),
      "Check axis order"
    )
  }
)


# ------------------------------------------------------------
# 13. Test invalid extent
# ------------------------------------------------------------

test_that(
  "invalid extent values produce an error",
  {
    invalid_extent_input <- example_input
    
    invalid_extent_input$Extent[1] <- 1.5
    
    expect_error(
      predict_variety(invalid_extent_input),
      "Check axis order"
    )
  }
)


# ------------------------------------------------------------
# 14. Test invalid eccentricity
# ------------------------------------------------------------

test_that(
  "invalid eccentricity values produce an error",
  {
    invalid_eccentricity_input <- example_input
    
    invalid_eccentricity_input$Eccentricity[1] <- 1
    
    expect_error(
      predict_variety(invalid_eccentricity_input),
      "Check axis order"
    )
  }
)