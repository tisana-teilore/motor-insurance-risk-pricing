source("04_data_preparation.R")

# Prepare risk categories
prepare_groups <- function(data) {

    data$driver_group <- cut(
        data$driver_age,
        breaks = c(17, 25, 40, 60, Inf),
        labels = c("18-25", "26-40", "41-60", "61+")
    )

    data$vehicle_group <- cut(
        data$vehicle_age,
        breaks = c(-1, 15, 25, 35, Inf),
        labels = c("0-15", "16-25", "26-35", "36+")
    )

    # Set reference categories
    data$driver_group <- relevel(
        data$driver_group, ref = "41-60"
    )

    data$vehicle_group <- relevel(
        data$vehicle_group, ref = "16-25"
    )

    data$circulation_area <- factor(
        data$circulation_area,
        levels = c("R", "U")
    )

    return(data)
}

train <- prepare_groups(train)
validation <- prepare_groups(validation)

# Check training data
stopifnot(
    all(train$liability_exposure > 0),
    all(train$liability_exposure <= 1),
    all(train$liability_claims >= 0),
    all(train$liability_claims ==
        floor(train$liability_claims))
)

# Fit Poisson regression model
model <- glm(
    liability_claims ~
        driver_group +
        vehicle_group +
        circulation_area,
    family = poisson(link = "log"),
    offset = log(liability_exposure),
    data = train,
    na.action = na.fail
)

# Model results
summary(model)

# Calculate risk multipliers
risk_coefficients <- data.frame(
    Factor = names(coef(model)),
    Coefficient = coef(model),
    RiskMultiplier = exp(coef(model))
)

print(risk_coefficients)

# Check overdispersion
dispersion <- sum(
    residuals(model, type = "pearson")^2
) / df.residual(model)

print(dispersion)