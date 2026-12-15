source("04_data_preparation.R")

# Driver age groups
train$driver_group <- cut(
    train$driver_age,
    breaks = c(17, 25, 40, 60, Inf),
    labels = c("18-25", "26-40", "41-60", "61+")
)

# Vehicle age groups
train$vehicle_group <- cut(
    train$vehicle_age,
    breaks = c(-1, 15, 25, 35, Inf),
    labels = c("0-15", "16-25", "26-35", "36+")
)

# Driver age risk
driver_risk <- aggregate(
    cbind(liability_claims, liability_exposure) ~ driver_group,
    data = train,
    FUN = sum
)

driver_risk$frequency <-
    driver_risk$liability_claims /
    driver_risk$liability_exposure

print(driver_risk)

# Vehicle age risk
vehicle_risk <- aggregate(
    cbind(liability_claims, liability_exposure) ~ vehicle_group,
    data = train,
    FUN = sum
)

vehicle_risk$frequency <-
    vehicle_risk$liability_claims /
    vehicle_risk$liability_exposure

print(vehicle_risk)

# Circulation area risk
area_risk <- aggregate(
    cbind(liability_claims, liability_exposure) ~ circulation_area,
    data = train,
    FUN = sum
)

area_risk$frequency <-
    area_risk$liability_claims /
    area_risk$liability_exposure

print(area_risk)