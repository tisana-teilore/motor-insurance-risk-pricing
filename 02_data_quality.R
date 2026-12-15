library(DBI)
library(RSQLite)

# Connect to database
con <- dbConnect(SQLite(), "data/insurance.db")

# Check duplicate records by insured ID and year
dbGetQuery(con, "
    SELECT insured_id, year, COUNT(*) AS records
    FROM insurance
    GROUP BY insured_id, year
    HAVING COUNT(*) > 1
")

# Check missing values
dbGetQuery(con, "
    SELECT
        SUM(driver_age IS NULL) AS missing_driver_age,
        SUM(vehicle_age IS NULL) AS missing_vehicle_age,
        SUM(vehicle_value IS NULL) AS missing_vehicle_value,
        SUM(liability_exposure IS NULL) AS missing_exposure
    FROM insurance
")

# Check invalid exposure
dbGetQuery(con, "
    SELECT year, COUNT(*) AS invalid_exposure
    FROM insurance
    WHERE liability_exposure <= 0
       OR liability_exposure > 1
    GROUP BY year
")

dbDisconnect(con)