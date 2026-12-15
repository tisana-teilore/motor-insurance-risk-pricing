source("10_risk_pricing.R")

# Connect to database
con <- dbConnect(SQLite(), "data/insurance.db")

# Select 2024 test data
test <- dbGetQuery(con, "
    SELECT
        insured_id,
        year,
        driver_age,
        vehicle_age,
        circulation_area,
        liability_exposure,
        liability_claims,
        liability_incurred
    FROM insurance
    WHERE year = 2024
      AND liability_exposure > 0
      AND driver_age IS NOT NULL
      AND vehicle_age IS NOT NULL
      AND circulation_area IN ('U', 'R')
")

dbDisconnect(con)

# Check test data
stopifnot(
    nrow(test) > 0,
    all(complete.cases(test)),
    all(test$liability_exposure <= 1),
    all(test$liability_claims >= 0),
    all(test$liability_claims ==
        floor(test$liability_claims)),
    all(is.finite(test$liability_incurred)),
    all(test$liability_incurred >= 0)
)

# Apply existing risk categories
test$driver_group <- cut(
    test$driver_age,
    breaks = c(17, 25, 40, 60, Inf),
    labels = c("18-25", "26-40", "41-60", "61+")
)

test$vehicle_group <- cut(
    test$vehicle_age,
    breaks = c(-1, 15, 25, 35, Inf),
    labels = c("0-15", "16-25", "26-35", "36+")
)

test$circulation_area <- factor(
    test$circulation_area,
    levels = c("R", "U")
)

stopifnot(all(complete.cases(test)))

# Predict claim counts
test$predicted_claims <- predict(
    final_model,
    newdata = test,
    type = "response"
)

# Predict annual frequency
annual_test <- test
annual_test$liability_exposure <- 1

test$predicted_frequency <- predict(
    final_model,
    newdata = annual_test,
    type = "response"
)

# Apply fixed risk thresholds
test$risk_score <-
    test$predicted_frequency /
    as.numeric(base_frequency)

test$risk_group <- cut(
    test$risk_score,
    breaks = c(-Inf, thresholds, Inf),
    labels = c("Low", "Medium", "High")
)

# Predict annual pure premium and losses
test$pure_premium <-
    test$predicted_frequency * average_severity

test$predicted_losses <-
    test$pure_premium * test$liability_exposure

# Calculate relative error
relative_error <- function(predicted, actual) {
    ifelse(
        actual > 0,
        (predicted - actual) / actual * 100,
        NA_real_
    )
}

# Final validation results
final_validation <- data.frame(
    Observations = nrow(test),
    ActualClaims = sum(test$liability_claims),
    PredictedClaims = sum(test$predicted_claims),
    ActualLosses = sum(test$liability_incurred),
    PredictedLosses = sum(test$predicted_losses)
)

final_validation$ClaimErrorPercent <- with(
    final_validation,
    relative_error(PredictedClaims, ActualClaims)
)

final_validation$LossErrorPercent <- with(
    final_validation,
    relative_error(PredictedLosses, ActualLosses)
)

print(final_validation)

# Validation by risk group
risk_validation <- aggregate(
    cbind(
        liability_exposure,
        liability_claims,
        predicted_claims,
        liability_incurred,
        predicted_losses
    ) ~ risk_group,
    data = test,
    FUN = sum
)

risk_validation$LossErrorPercent <- with(
    risk_validation,
    relative_error(
        predicted_losses,
        liability_incurred
    )
)

print(risk_validation)