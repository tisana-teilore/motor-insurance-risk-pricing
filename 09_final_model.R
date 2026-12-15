source("04_data_preparation.R")

# Select development data
final_data <- development

# Create driver age groups
final_data$driver_group <- cut(
    final_data$driver_age,
    breaks = c(17, 25, 40, 60, Inf),
    labels = c("18-25", "26-40", "41-60", "61+")
)

# Create vehicle age groups
final_data$vehicle_group <- cut(
    final_data$vehicle_age,
    breaks = c(-1, 15, 25, 35, Inf),
    labels = c("0-15", "16-25", "26-35", "36+")
)

# Set reference categories
final_data$driver_group <- relevel(
    final_data$driver_group, ref = "41-60"
)

final_data$vehicle_group <- relevel(
    final_data$vehicle_group, ref = "16-25"
)

final_data$circulation_area <- factor(
    final_data$circulation_area,
    levels = c("R", "U")
)

# Check data quality
stopifnot(
    setequal(unique(final_data$year), c(2022, 2023)),
    all(complete.cases(final_data)),
    all(final_data$liability_exposure > 0),
    all(final_data$liability_exposure <= 1),
    all(final_data$liability_claims >= 0),
    all(final_data$liability_claims ==
        floor(final_data$liability_claims))
)

# Train final model
final_model <- glm(
    liability_claims ~
        driver_group +
        vehicle_group +
        circulation_area,
    family = poisson(link = "log"),
    offset = log(liability_exposure),
    data = final_data,
    na.action = na.fail
)

stopifnot(final_model$converged)

# Base annual claim frequency
base_frequency <- exp(coef(final_model)[1])

print(base_frequency)

# Final risk coefficients
final_coefficients <- data.frame(
    Factor = names(coef(final_model))[-1],
    RiskMultiplier = exp(coef(final_model)[-1])
)

print(final_coefficients)

# Check overdispersion
final_dispersion <- sum(
    residuals(final_model, type = "pearson")^2
) / df.residual(final_model)

print(final_dispersion)

# Check training observations
print(table(final_data$year))