library(DBI)
library(RSQLite)

con <- dbConnect(SQLite(), "data/insurance.db")

# Select development data
development <- dbGetQuery(con, "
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
    WHERE year IN (2022, 2023)
      AND liability_exposure > 0
      AND driver_age IS NOT NULL
      AND vehicle_age IS NOT NULL
      AND circulation_area IN ('U', 'R')
")

# Separate training and validation data
train <- subset(development, year == 2022)
validation <- subset(development, year == 2023)

# Check dataset sizes
table(development$year)

# Explore training risk factors
summary(train$driver_age)
summary(train$vehicle_age)
table(train$circulation_area)

dbDisconnect(con)