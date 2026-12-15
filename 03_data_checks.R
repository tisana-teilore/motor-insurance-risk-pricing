library(DBI)
library(RSQLite)

con <- dbConnect(SQLite(), "data/insurance.db")

# Check zero exposure records
dbGetQuery(con, "
    SELECT year, liability_exposure,
           liability_claims, liability_incurred
    FROM insurance
    WHERE liability_exposure <= 0
      AND year IN (2022, 2023)
")

# Check claims and losses
dbGetQuery(con, "
    SELECT
        SUM(liability_claims < 0) AS negative_claims,
        SUM(liability_incurred < 0) AS negative_losses,
        SUM(liability_claims = 0 AND
            liability_incurred > 0) AS losses_without_claims
    FROM insurance
    WHERE year IN (2022, 2023)
")

dbDisconnect(con)