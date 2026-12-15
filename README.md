# Motor Insurance Risk Pricing & Model Validation

## Project Overview

This project develops and validates a motor insurance
risk pricing model for third-party liability coverage.

The main objectives are to:

- Estimate annual claim frequency.
- Calculate individual risk multipliers.
- Classify insurance policies into risk groups.
- Estimate annual pure risk premiums.
- Evaluate predictive performance through temporal validation.
- Develop an interactive Excel pricing calculator.

## Excel Risk Calculator

![Excel Risk Pricing Calculator](images/calculator.png)

The interactive calculator allows users to enter:

- Driver age
- Vehicle age
- Circulation area (urban or rural)

The calculator automatically returns individual risk
multipliers, combined risk score, risk classification,
predicted annual claim frequency and annual pure premium.

[Download the Excel Calculator](Motor_Insurance_Risk_Pricing.xlsx)

The calculator uses model parameters estimated in R
and imported through Power Query.

Input validation rules restrict manually entered values
to supported categories and age ranges.

## Tools and Technologies

| Tool | Application |
|---|---|
| R | Statistical modelling and validation |
| SQL / SQLite | Data extraction and quality checks |
| Excel | Interactive risk pricing calculator |
| Power Query | Model parameter import |
| Git / GitHub | Version control and documentation |

## Dataset

An anonymised motor insurance dataset from a Spanish
insurer covering 2022–2024.

| Dataset characteristic | Value |
|---|---:|
| Original observations | 354,140 |
| Variables | 47 |
| Excluded observations | 51 |
| Retained observations | 354,089 |

### Data Source

Espinosa, P., Lledó, J., & Atance, D. (2026).

A detailed dataset of motor insurance policies with
coverage-specific financial information.

https://doi.org/10.17632/sw4jmdb2sm.1

Dataset licence: CC BY 4.0.

The original dataset is not included in this repository.

## Data Preparation

SQL was used to extract the variables required for
third-party liability risk modelling.

Data quality checks included:

- Missing values
- Duplicate policy-year observations
- Invalid exposure values
- Negative claim counts and incurred losses
- Consistency between claim counts and incurred losses

Observations that did not satisfy the model's selection
criteria were excluded.

## Statistical Methodology

A Poisson Generalized Linear Model (GLM) with a log link
and an exposure offset was implemented to estimate
claim frequency.

The model accounts for differences in the observed
insurance exposure period.

### Risk Factors

| Risk factor | Reference category |
|---|---|
| Driver age | 41–60 years |
| Vehicle age | 16–25 years |
| Circulation area | Rural |

### Model Development and Temporal Validation

| Period | Purpose | Observations |
|---|---|---:|
| 2022 | Initial model training | 67,171 |
| 2023 | Model validation | 118,834 |
| 2022–2023 | Final model training | 186,005 |
| 2024 | Out-of-time testing | 168,084 |

The 2024 outcomes were not used to estimate the final
model coefficients or risk group thresholds.

## Risk Pricing

The annual pure premium is calculated as:

**Annual Pure Premium = Annual Claim Frequency × Average Claim Severity**

Average claim severity is estimated by dividing total
historical liability incurred losses by the number
of liability claims.

### Final Model Parameters

| Parameter | Value |
|---|---:|
| Base annual claim frequency | 0.148154 |
| Average claim severity | 1,212.10 |
| Base annual pure premium | 179.58 |

Monetary values are assumed to be in EUR.

### Risk Multipliers

| Risk factor | Multiplier |
|---|---:|
| Driver age 18–25 | 1.520673 |
| Driver age 26–40 | 0.934599 |
| Driver age 41–60 | 1.000000 |
| Driver age 61+ | 0.933924 |
| Vehicle age 0–15 | 1.264031 |
| Vehicle age 16–25 | 1.000000 |
| Vehicle age 26–35 | 0.946138 |
| Vehicle age 36+ | 0.835730 |
| Rural circulation area | 1.000000 |
| Urban circulation area | 1.091530 |

### Risk Classification

Risk group thresholds are derived from quantiles of
the development-period risk score distribution.

| Risk group | Development observations | Mean annual pure premium |
|---|---:|---:|
| Low | 74,764 | 158.98 |
| Medium | 52,268 | 182.54 |
| High | 58,973 | 219.38 |

The thresholds are portfolio-specific and were fixed
before evaluating the 2024 outcomes.

## Model Validation Results

### 2024 Portfolio Results

| Metric | Actual | Predicted |
|---|---:|---:|
| Claim count | 18,811 | 18,832.58 |
| Incurred losses | 24,406,971 | 22,827,051 |

### Comparison with Baseline Model

The baseline model uses a constant historical claim
frequency adjusted for exposure. Both models use
the same historical average claim severity.

| Metric | Baseline | Poisson GLM |
|---|---:|---:|
| Claim count error | +2.00% | +0.11% |
| Aggregate loss error | -4.71% | -6.47% |
| Mean Poisson deviance | 0.531074 | 0.528866 |

The GLM achieved better aggregate claim count
calibration and approximately 0.42% lower
mean Poisson deviance.

However, the baseline model produced a more accurate
aggregate loss prediction.

### Validation by Risk Group

| Risk group | Actual frequency | Predicted frequency | Loss error |
|---|---:|---:|---:|
| Low | 0.1310 | 0.1305 | -11.53% |
| Medium | 0.1513 | 0.1506 | -4.87% |
| High | 0.1765 | 0.1787 | -1.31% |

Observed annual claim frequency increased across
the three predicted risk groups.

However, incurred losses were underestimated
in all three groups.

## Key Findings

- The GLM improved claim count calibration
  compared with the baseline model.
- Predicted risk groups differentiated policies
  by observed claim frequency.
- Aggregate loss predictions remained underestimated.
- Historical average claim severity was lower than
  observed average severity in 2024.
- The constant severity assumption limits the
  accuracy of individual risk premium estimates.

## Model Limitations

- Only three explanatory risk factors were included.
- Overdispersion was detected, with a final dispersion
  estimate of 1.405.
- Confidence intervals adjusted for overdispersion
  do not explicitly account for repeated policies.
- Average claim severity is assumed constant across
  all risk profiles.
- The improvement in mean Poisson deviance is small.
- 105,306 unique policy IDs appear in both development
  and test datasets.
- Validation uses observed exposure and does not
  independently evaluate entirely new policies.
- Predictor availability at policy inception has
  not been independently verified.
- Incurred losses include paid amounts and outstanding
  reserves and may change over time.
- The model was tested on one insurer's portfolio
  and one final test year.
- Monetary values are assumed to be in EUR because
  the dataset documentation does not explicitly
  specify the currency.

## Future Improvements

Potential extensions include:

- Developing a separate claim severity model.
- Evaluating additional risk factors.
- Comparing alternative claim frequency models.
- Accounting for repeated policy observations.
- Validating the model on additional unseen data.
- Introducing automated tests and model monitoring.

## Repository Structure

```text
motor-insurance-risk-pricing/
├── 01_data_import.R
├── 02_data_quality.R
├── 03_data_checks.R
├── 04_data_preparation.R
├── 05_risk_analysis.R
├── 06_risk_model.R
├── 07_model_validation.R
├── 08_model_diagnostics.R
├── 09_final_model.R
├── 10_risk_pricing.R
├── 11_final_validation.R
├── 12_validation_summary.R
├── 13_export_results.R
├── outputs/
├── images/
│   └── calculator.png
├── Motor_Insurance_Risk_Pricing.xlsx
├── .gitignore
└── README.md
```

## Reproducibility

### Environment

- R 4.6.1
- DBI 1.4.0
- RSQLite 3.54.1

### Instructions

1. Download the original dataset using the DOI
   provided above.

2. Create a `data/` directory in the project root.

3. Place the original CSV file inside the directory
   without changing its filename:

   `Dataset of motor insurance portfolio.csv`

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

Intermediate analysis and diagnostic scripts
can also be executed separately.

### Excel Calculator

Open `Motor_Insurance_Risk_Pricing.xlsx` in Excel.

Power Query source paths may need updating before
refreshing model parameters on another computer.

## Disclaimer

This is an educational financial engineering project.

The calculated premium represents expected risk cost,
not a commercial insurance price.

Expenses, profit margins, taxes and other commercial
pricing adjustments are excluded.

The model is not intended for production insurance pricing.

## Author

**Tisana Teilore**

Financial Engineering Student

Riga Technical University