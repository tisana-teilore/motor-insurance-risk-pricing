source("12_validation_summary.R")

# Create output folder
dir.create("outputs", showWarnings = FALSE)

# Export pricing parameters
pricing_parameters <- data.frame(
    Parameter = c(
        "BaseFrequency",
        "AverageSeverity",
        "BasePremium",
        "LowRiskThreshold",
        "HighRiskThreshold"
    ),
    Value = c(
        base_frequency,
        average_severity,
        base_premium,
        thresholds
    )
)

write.csv2(
    pricing_parameters,
    "outputs/pricing_parameters.csv",
    row.names = FALSE
)

# Export risk coefficients
write.csv2(
    final_coefficients,
    "outputs/risk_coefficients.csv",
    row.names = FALSE
)

# Export validation results
write.csv2(
    final_validation,
    "outputs/final_validation.csv",
    row.names = FALSE
)

write.csv2(
    comparison,
    "outputs/model_comparison.csv",
    row.names = FALSE
)

write.csv2(
    risk_validation,
    "outputs/risk_validation.csv",
    row.names = FALSE
)

# Check exported files
print(list.files("outputs"))