source("06_risk_model.R")

# Check validation data
stopifnot(
    all(complete.cases(validation)),
    all(validation$liability_exposure > 0),
    all(validation$liability_exposure <= 1),
    all(validation$liability_claims >= 0),
    all(validation$liability_claims ==
        floor(validation$liability_claims))
)

# Predict claims
validation$predicted_claims <- predict(
    model,
    newdata = validation,
    type = "response"
)

# Baseline model
baseline_frequency <-
    sum(train$liability_claims) /
    sum(train$liability_exposure)

validation$baseline_claims <-
    baseline_frequency * validation$liability_exposure

# Calculate totals
actual <- sum(validation$liability_claims)
predicted <- sum(validation$predicted_claims)
baseline <- sum(validation$baseline_claims)

stopifnot(actual > 0)

# Calculate prediction errors
validation_results <- data.frame(
    ActualClaims = actual,
    PredictedClaims = predicted,
    BaselineClaims = baseline,
    ModelErrorPercent = (predicted - actual) / actual * 100,
    BaselineErrorPercent = (baseline - actual) / actual * 100
)

print(validation_results)

# Mean Poisson deviance
poisson_deviance <- function(actual, predicted) {
    stopifnot(all(predicted > 0))

    terms <- predicted - actual
    positive <- actual > 0

    terms[positive] <- terms[positive] +
        actual[positive] *
        log(actual[positive] / predicted[positive])

    2 * mean(terms)
}

model_deviance <- poisson_deviance(
    validation$liability_claims,
    validation$predicted_claims
)

baseline_deviance <- poisson_deviance(
    validation$liability_claims,
    validation$baseline_claims
)

model_comparison <- data.frame(
    Model = c("Baseline", "Poisson GLM"),
    Deviance = c(baseline_deviance, model_deviance)
)

print(model_comparison)

# Validation by driver age group
group_validation <- aggregate(
    cbind(liability_claims, predicted_claims) ~ driver_group,
    data = validation,
    FUN = sum
)

group_validation$ErrorPercent <- with(
    group_validation,
    ifelse(
        liability_claims > 0,
        (predicted_claims - liability_claims) /
            liability_claims * 100,
        NA_real_
    )
)

print(group_validation)