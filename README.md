# Motor Insurance Risk Pricing & Model Validation

## Project Overview

This project develops and validates a motor insurance
risk pricing model for third-party liability coverage.

The objectives are to:

- Estimate annual claim frequency.
- Calculate individual risk multipliers.
- Classify policies into risk groups.
- Estimate annual pure risk premiums.
- Evaluate model performance using historical data
  and out-of-time validation.

## Tools and Technologies

- R – statistical modelling and model validation
- SQL / SQLite – data preparation and quality checks
- Excel – interactive risk pricing calculator
- Power Query – model parameter import
- Git and GitHub – version control

## Dataset

An anonymised motor insurance dataset covering
January 2022 to December 2024.

- Original observations: 354,140
- Variables: 47
- Excluded observations: 51
- Final observations: 354,089

Source:

Espinosa, P., Lledó, J., & Atance, D. (2026).
A detailed dataset of motor insurance policies with
coverage-specific financial information.

https://doi.org/10.17632/sw4jmdb2sm.1

Licence: CC BY 4.0.

## Data Preparation

SQL was used to extract the variables required for
third-party liability risk modelling.

Data quality checks included:

- Missing values
- Duplicate policy-year observations
- Invalid exposure values
- Negative claim counts and incurred losses
- Consistency between claim counts and losses

Observations that did not satisfy the model's
data selection criteria were excluded.

## Model Development

A Poisson Generalized Linear Model (GLM) with a
log link and an exposure offset was implemented.

The model uses three risk factors:

- Driver age
- Vehicle age
- Circulation area

Reference categories:

- Driver age: 41–60 years
- Vehicle age: 16–25 years
- Circulation area: rural

## Temporal Validation

| Period | Purpose | Observations |
|---|---|---:|
| 2022 | Initial training | 67,171 |
| 2023 | Model validation | 118,834 |
| 2022–2023 | Final training | 186,005 |
| 2024 | Out-of-time testing | 168,084 |

The 2024 outcomes were not used to estimate
the final model parameters or risk thresholds.

## Risk Pricing

The annual pure premium is calculated as:

Annual Pure Premium =
Predicted Annual Claim Frequency × Average Claim Severity

The average claim severity is estimated from total
historical liability incurred losses divided by
the number of liability claims.

Final model parameters:

| Parameter | Value |
|---|---:|
| Base annual claim frequency | 0.148154 |
| Average claim severity | 1,212.10 |
| Base annual pure premium | 179.58 |

Monetary values are assumed to be in EUR.

Risk groups are defined using quantiles of the
development-period risk score distribution.

## Model Validation Results

### 2024 Portfolio Results

| Metric | Actual | Predicted |
|---|---:|---:|
| Claim count | 18,811 | 18,832.58 |
| Incurred losses | 24,406,971 | 22,827,051 |

### Model Comparison

| Metric | Baseline | Poisson GLM |
|---|---:|---:|
| Claim count error | +2.00% | +0.11% |
| Aggregate loss error | -4.71% | -6.47% |
| Mean Poisson deviance | 0.531074 | 0.528866 |

The GLM achieved better claim count calibration
and slightly lower mean Poisson deviance.

However, the baseline model produced a more
accurate aggregate loss prediction.

### Validation by Risk Group

| Risk group | Actual annual frequency | Predicted annual frequency | Loss error |
|---|---:|---:|---:|
| Low | 0.1310 | 0.1305 | -11.53% |
| Medium | 0.1513 | 0.1506 | -4.87% |
| High | 0.1765 | 0.1787 | -1.31% |

Observed claim frequency increased across the
three predicted risk groups.

However, incurred losses were underestimated
in all three groups.

## Excel Risk Calculator

The interactive calculator allows users to enter:

- Driver age
- Vehicle age
- Circulation area

The calculator automatically returns:

- Individual risk multipliers
- Combined risk multiplier
- Risk classification
- Predicted annual claim frequency
- Estimated annual pure premium

Data validation rules restrict manually entered
values to the supported input categories and ranges.

Model parameters are imported from R-generated
CSV files using Power Query.

## Model Limitations

- Overdispersion was detected, with a final
  dispersion estimate of 1.405.
- Confidence intervals adjusted for overdispersion
  do not explicitly account for repeated policies.
- Average claim severity is assumed constant
  across all risk profiles.
- Historical severity underestimated 2024 claim costs.
- The improvement in mean Poisson deviance
  compared with the baseline model was small.
- 105,306 unique policy IDs appear in both
  development and test datasets.
- Validation uses observed exposure and is not
  an independent test on entirely new policies.
- Predictor availability at policy inception
  has not been independently verified.
- Incurred losses include paid amounts and
  outstanding reserves and may change over time.
- Risk thresholds are portfolio-specific.
- Monetary values are assumed to be in EUR;
  the dataset documentation does not explicitly
  specify the currency.

The calculated premium represents expected risk
cost rather than a commercial insurance price.
Expenses, profit margins and other commercial
pricing adjustments are excluded.

This is an educational project and is not
intended for production insurance pricing.

## Reproducibility

### Environment

- R 4.6.1
- DBI 1.4.0
- RSQLite 3.54.1

### Instructions

1. Download the original dataset from the source
   provided above.

2. Create a data/ directory in the project root.

3. Place the original CSV file inside that directory
   without changing its filename:

   Dataset of motor insurance portfolio.csv

4. Install the required R packages:

```r
install.packages(c("DBI", "RSQLite"))
```

5. Run the following commands from the project root:

```r
source("01_data_import.R")
source("13_export_results.R")
```

These scripts recreate the SQLite database,
final model, validation results and CSV exports.

The intermediate analysis and diagnostic scripts
can also be executed separately.

### Excel

Open Motor_Insurance_Risk_Pricing.xlsx.

The workbook contains the model parameters,
risk coefficients and interactive calculator.

Power Query source paths may need updating
before refreshing the data on another computer.

## Author

Tisana Teilore
Financial Engineering Student
Riga Technical University