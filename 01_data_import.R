# Load database libraries
library(DBI)
library(RSQLite)

# Import insurance data
insurance <- read.csv(
    "data/Dataset of motor insurance portfolio.csv",
    sep = ";"
)

# Check dataset dimensions
dim(insurance)

# Check column names
names(insurance)

# Check observations by year
table(insurance$year)

# Create SQLite database
con <- dbConnect(SQLite(), "data/insurance.db")

# Import data into SQL table
dbWriteTable(con, "insurance", insurance, overwrite = TRUE)

# Check database tables
dbListTables(con)

# Verify imported row count
dbGetQuery(con, "SELECT COUNT(*) AS total_rows FROM insurance")

# Close database connection
dbDisconnect(con)