source("11_final_validation.R")

# Baseline frequency
baseline_frequency <-
    sum(final_data$liability_claims) /
    sum(final_data$liability_exposure)

test$baseline_claims <-
    baseline_frequency * test$liability_exposure

test$baseline_losses <-
    test$baseline_claims * average_severity

# Poisson deviance
poisson_deviance <- function(actual, predicted) {
    stopifnot(all(predicted > 0))

    terms <- predicted - actual
    positive <- actual > 0

    terms[positive] <- terms[positive] +
        actual[positive] *
        log(actual[positive] / predicted[positive])

    2 * mean(terms)
}

# Compare models
comparison <- data.frame(
    Model = c("Baseline", "Poisson GLM"),
    PredictedClaims = c(
        sum(test$baseline_claims),
        sum(test$predicted_claims)
    ),
    PredictedLosses = c(
        sum(test$baseline_losses),
        sum(test$predicted_losses)
    ),
    Deviance = c(
        poisson_deviance(
            test$liability_claims,
            test$baseline_claims
        ),
        poisson_deviance(
            test$liability_claims,
            test$predicted_claims
        )
    )
)

# Correct prediction errors
actual_claims <- sum(test$liability_claims)
actual_losses <- sum(test$liability_incurred)

stopifnot(actual_claims > 0, actual_losses > 0)

comparison$ClaimErrorPercent <-
    (comparison$PredictedClaims - actual_claims) /
    actual_claims * 100

comparison$LossErrorPercent <-
    (comparison$PredictedLosses - actual_losses) /
    actual_losses * 100

print(comparison)

# Risk group calibration
risk_validation$ActualFrequency <- with(
    risk_validation,
    liability_claims / liability_exposure
)

risk_validation$PredictedFrequency <- with(
    risk_validation,
    predicted_claims / liability_exposure
)

risk_validation$ActualSeverity <- with(
    risk_validation,
    liability_incurred / liability_claims
)

print(risk_validation)

# Actual average severity in 2024
print(actual_losses / actual_claims)