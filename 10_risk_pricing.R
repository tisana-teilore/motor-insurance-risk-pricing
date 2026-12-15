source("09_final_model.R")

# Calculate average claim severity
stopifnot(
    all(is.finite(final_data$liability_incurred)),
    all(final_data$liability_incurred >= 0),
    sum(final_data$liability_claims) > 0
)

average_severity <-
    sum(final_data$liability_incurred) /
    sum(final_data$liability_claims)

# Calculate base annual pure premium
base_premium <- as.numeric(base_frequency) *
    average_severity

# Predict annual claim frequency
annual_data <- final_data
annual_data$liability_exposure <- 1

final_data$predicted_frequency <- predict(
    final_model,
    newdata = annual_data,
    type = "response"
)

# Calculate combined risk multiplier
final_data$risk_score <-
    final_data$predicted_frequency /
    as.numeric(base_frequency)

# Define risk thresholds from development data
thresholds <- quantile(
    final_data$risk_score,
    probs = c(1/3, 2/3),
    type = 1,
    names = FALSE
)

stopifnot(thresholds[1] < thresholds[2])

# Assign risk groups
final_data$risk_group <- cut(
    final_data$risk_score,
    breaks = c(-Inf, thresholds, Inf),
    labels = c("Low", "Medium", "High")
)

# Calculate annual pure premium
final_data$pure_premium <-
    final_data$predicted_frequency *
    average_severity

# Display results
print(average_severity)
print(base_premium)
print(thresholds)
print(table(final_data$risk_group))

# Average premium by risk group
print(aggregate(
    pure_premium ~ risk_group,
    data = final_data,
    FUN = mean
))