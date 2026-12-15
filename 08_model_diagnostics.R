source("06_risk_model.R")

# Check model convergence
stopifnot(model$converged)

# Adjust standard errors for overdispersion
adjusted_summary <- summary(
    model,
    dispersion = dispersion
)

# Extract coefficients and standard errors
estimates <- coef(model)
standard_errors <- adjusted_summary$coefficients[, 2]

# Calculate 95% confidence intervals
critical_value <- qnorm(0.975)

coefficient_intervals <- data.frame(
    Factor = names(estimates),
    RiskMultiplier = exp(estimates),
    Lower95 = exp(estimates -
        critical_value * standard_errors),
    Upper95 = exp(estimates +
        critical_value * standard_errors)
)

# Exclude intercept from risk multiplier table
coefficient_intervals <- subset(
    coefficient_intervals,
    Factor != "(Intercept)"
)

print(coefficient_intervals)

# Display dispersion
print(dispersion)