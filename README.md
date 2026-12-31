# R Predictive Analytics & Forecasting Suite

[![Live Interactive Workbench](https://img.shields.io/badge/Streamlit-Interactive%20Workbench-FF4B4B?logo=streamlit&logoColor=white)](https://r-predictive-analytics-forecasting-suite.streamlit.app)
[![R](https://img.shields.io/badge/R-4.3%2B%20Tidyverse%20%7C%20caret%20%7C%20forecast-276DC3?logo=r&logoColor=white)](r_scripts/)
[![Notebook](https://img.shields.io/badge/Jupyter-Walkthrough%20Notebook-F37626?logo=jupyter&logoColor=white)](notebooks/predictive_analytics_suite.ipynb)
[![Tests](https://img.shields.io/badge/Pytest-Unit%20%26%20Hygiene%20Tested-0A9EDC?logo=pytest&logoColor=white)](tests/test_predictive_suite.py)

> **Live Interactive Workbench:** [R Predictive Analytics & Forecasting Suite](https://r-predictive-analytics-forecasting-suite.streamlit.app)

An end-to-end **Statistical Modeling, Classification & Forecasting Suite in R** consolidating five foundational analytics workflows—**Telco Churn Classification**, **ARIMA Retail Demand Forecasting**, **Decision Tree & Random Forest Classification**, **Leakage-Free SVM vs. Neural Network Evaluation**, and **OLS vs. GLS AR(1) Regression Diagnostics**. Every script has been audited for ML hygiene and paired with an interactive 4-tab **Streamlit Companion Workbench** and automated `pytest` verification.

| Project Snapshot | Details |
|---|---|
| **Business Domain** | Customer Churn Retention, Retail Demand Planning & Statistical Diagnostics |
| **Pipeline Scope** | 5 modular R scripts (`N = 7,032` Telco cohort, 34-month Retail sales + `AirPassengers`, Heart Disease, Student Pass/Fail, Ad-Spend OLS/GLS) |
| **Core Tools** | R (`dplyr`, `ggplot2`, `caret`, `forecast`, `tseries`, `rpart`, `randomForest`, `e1071`, `neuralnet`, `pROC`, `lmtest`, `nlme`, `car`), Python (`streamlit`, `plotly`, `pytest`) |
| **Primary Deliverable** | 5 bug-audited R pipelines, 4 analytical charts, walkthrough notebook, and a 4-tab Streamlit Workbench |
| **Key Engineering Impact** | Audited and fixed **4 real ML/code defects** (target leakage, ID memorization, runtime prediction bug, and residual autocorrelation) |

---

## 1. Business Context & Problem Statement

Business analysts and data scientists are routinely asked to solve five core predictive problems: flagging customers likely to churn, forecasting monthly revenue, comparing tree-based vs. neural classifiers, and verifying whether regression assumptions actually hold. Yet classroom or prototype scripts frequently hide subtle defects—like **target leakage** (accidentally leaving the answer key inside the predictors) or **autocorrelated residuals**—that produce misleading accuracy metrics.

This suite turns five predictive modeling workflows into clean, reproducible R pipelines with explicit ML-hygiene audits and an interactive browser workbench for non-technical stakeholders.

---

## 2. What I Did, How I Did It & Business Impact

- **Refactored 5 predictive modeling workflows in R (`r_scripts/`):** Replaced hardcoded local paths with clean relative paths and modular sections covering Telco Churn (`N = 7,032`, `26.42%` churn), 34-month Retail Sales & `AirPassengers` 12-month ARIMA forecasting, Heart Disease Decision Tree/Random Forest, SVM vs. Neural Net, and Ad-Spend OLS/GLS diagnostics.
- **Audited and fixed 4 critical ML and code defects:**
  1. **Target Leakage Fix (`04_svm_neuralnet_leakage_free.R`):** Removed `math.score` from the feature matrix when predicting `Result = (math.score >= 40)` and moved Min-Max scaling strictly inside the training split so SVM and Neural Net accuracy reflects real generalization rather than memorizing the threshold.
  2. **ID Memorization Fix (`01_telco_churn_classification.R`):** Dropped `customerID` before fitting `glm()` / `randomForest()`, applied stratified 70/30 splitting, and added ROC/AUC and F1 evaluation.
  3. **Runtime & Typo Fix (`03_heart_disease_decision_tree_rf.R`):** Fixed `rf_pred` execution order before `confusionMatrix()`, removed a broken package typo, and added a built-in fallback dataset so the script runs immediately.
  4. **Autocorrelation Remedy (`05_regression_diagnostics_gls.R`):** Caught positive serial correlation in OLS residuals (`r = 0.9986`, **Durbin-Watson = `0.95`**) and fitted **`nlme::gls(correlation = corAR1())`** for reliable standard errors.
- **Built an interactive Streamlit Companion & automated test suite:** Created a 4-tab Streamlit Workbench (`streamlit_app.py`), a walkthrough notebook ([notebooks/predictive_analytics_suite.ipynb](notebooks/predictive_analytics_suite.ipynb)), 4 publication-grade charts, and `pytest` guards ([tests/test_predictive_suite.py](tests/test_predictive_suite.py)) verifying all 4 bug fixes directly against the R source files.

---

## 3. End-to-End Analytical Workflow

```mermaid
flowchart LR
    A["1. Data Prep & Hygiene<br/>Drop IDs & Target Leaks<br/>Train-Only Scaling"] --> B["2. Classification (R)<br/>Telco Churn · Heart Disease<br/>SVM vs. Neural Net"]
    A --> C["3. Forecasting & Diagnostics<br/>ADF Test → auto.arima()<br/>OLS → DW Test → GLS AR(1)"]
    B --> D["4. Automated Verification<br/>Pytest Math & R-Script<br/>Leakage/Hygiene Guards"]
    C --> D
    D --> E["5. Executive Delivery<br/>4 Charts + Notebook +<br/>4-Tab Streamlit Workbench"]
```

1. **Hygiene & Split Design:** Strips identifier columns and target leaks up front, using stratified train/test splits and train-only scaling.
2. **Classification Suite:** Compares Logistic Regression, Decision Trees, Random Forests, Radial SVM, and Neural Networks using confusion matrices, F1, and ROC/AUC.
3. **Time-Series Forecasting:** Checks stationarity via Augmented Dickey-Fuller (`adf.test`), applies differencing, fits `auto.arima()`, and validates white-noise residuals via `checkresiduals()`.
4. **Regression Diagnostics:** Tests OLS residuals with Durbin-Watson (`dwtest`) and VIF (`car::vif`), upgrading to Generalized Least Squares (`corAR1()`) when serial correlation is present.
5. **Interactive Delivery:** Mirrors verified datasets, risk scoring, forecasts, and diagnostics in `streamlit_app.py`.

---

## 4. Key Concepts Explained Simply

- **Target Leakage:** Accidentally giving a model a column that directly reveals the answer (like using `math.score` to predict math pass/fail), creating fake ~100% accuracy that collapses in production.
- **Stratified Train/Test Split:** Keeps the exact same churn percentage (`26.4%`) in both training and test sets so model accuracy is evaluated fairly.
- **Stationarity & ADF Test (`adf.test`):** Time-series models like ARIMA require stable patterns over time; an ADF `p > 0.05` signals a trend that must be differenced before forecasting.
- **ARIMA (`auto.arima`) & 95% Prediction Interval:** Combines past values, trends, and seasonality to forecast future months while showing the realistic high/low uncertainty band.
- **Durbin-Watson (DW) Statistic:** Checks whether regression errors repeat a pattern from one month to the next (`DW ≈ 2.0` is clean; `DW = 0.95` flags strong positive autocorrelation).
- **GLS with `corAR1()`:** Generalized Least Squares explicitly accounts for month-to-month error correlation so confidence intervals and p-values stay trustworthy.

---

## 5. Five Modular R Pipelines (`r_scripts/`)

| # | Script | Business Problem | Core R Packages | Verified Output / Hygiene Fix |
|---|---|---|---|---|
| **01** | [01_telco_churn_classification.R](r_scripts/01_telco_churn_classification.R) | Telecom Customer Churn (`N = 7,032`, `26.42%` churn) | `dplyr`, `ggplot2`, `caret`, `randomForest`, `pROC` | Dropped `customerID` leak; stratified 70/30 split; ROC/AUC & F1 |
| **02** | [02_arima_time_series_forecasting.R](r_scripts/02_arima_time_series_forecasting.R) | 34-Month Retail Sales & `AirPassengers` 12-Month Forecast | `forecast`, `tseries` | ADF non-stationarity (`p = 0.5306`), differencing, `auto.arima()`, `checkresiduals()` |
| **03** | [03_heart_disease_decision_tree_rf.R](r_scripts/03_heart_disease_decision_tree_rf.R) | Heart Disease (`N = 1,025`) / `airquality` Classification | `rpart`, `rpart.plot`, `randomForest`, `caret` | Fixed `rf_pred` ordering bug & typo; built-in fallback dataset |
| **04** | [04_svm_neuralnet_leakage_free.R](r_scripts/04_svm_neuralnet_leakage_free.R) | Student Math Pass/Fail: Radial SVM vs. Neural Net | `e1071`, `neuralnet`, `pROC` | **Fixed target leakage** (dropped `math.score`); train-only Min-Max scaling |
| **05** | [05_regression_diagnostics_gls.R](r_scripts/05_regression_diagnostics_gls.R) | Ad Spend vs. Monthly Sales OLS, VIF & Autocorrelation | `lmtest`, `nlme`, `car` | Exact OLS (`r = 0.9986`, `DW = 0.95`) → corrected via `gls(corAR1())` |

---

## 6. Visual Highlights

| Telco Churn Class Imbalance & Drivers | 34-Month Retail Sales & 12-Month Forecast |
|---|---|
| ![Telco Churn Drivers](assets/charts/01_telco_churn_drivers.png) | ![Retail Sales Forecast](assets/charts/02_retail_sales_arima_forecast.png) |
| *Highlights the `26.42%` churn cohort and top retention risk levers (short tenure, month-to-month contracts).* | *Projects 12 months ahead with 80% and 95% prediction bands.* |

| ML Hygiene & Leakage Audit Scorecard | OLS Fit & Residual Autocorrelation |
|---|---|
| ![ML Bug and Leakage Audit](assets/charts/03_ml_bug_and_leakage_audit.png) | ![OLS Regression Diagnostics](assets/charts/04_ols_regression_diagnostics.png) |
| *Summarizes the 4 verified code and ML-hygiene defects resolved across the R suite.* | *Visualizes the serial residual pattern (`DW = 0.95`) motivating GLS AR(1).* |

---

## 7. Repository Structure & Quick Start

```text
R-Predictive-Analytics-Forecasting-Suite/
├── assets/charts/                         # 4 verified analytical charts (1280×720 PNG)
│   ├── 01_telco_churn_drivers.png
│   ├── 02_retail_sales_arima_forecast.png
│   ├── 03_ml_bug_and_leakage_audit.png
│   └── 04_ols_regression_diagnostics.png
├── data/
│   └── README.md                          # Official Kaggle / UCI dataset download links
├── docs/
│   └── gemini_notebook_upload_pack.md
├── notebooks/
│   └── predictive_analytics_suite.ipynb   # Walkthrough Jupyter notebook
├── r_scripts/
│   ├── 01_telco_churn_classification.R
│   ├── 02_arima_time_series_forecasting.R
│   ├── 03_heart_disease_decision_tree_rf.R
│   ├── 04_svm_neuralnet_leakage_free.R
│   └── 05_regression_diagnostics_gls.R
├── scripts/
│   └── generate_charts.ps1                # Chart generator
├── src/
│   ├── __init__.py
│   └── predictive_suite.py                # Pure-Python analytical mirror for app & tests
├── tests/
│   └── test_predictive_suite.py           # Pytest math, R-script bug-fix & privacy guards
├── streamlit_app.py                       # 4-tab interactive Predictive Workbench
├── requirements.txt
├── .gitattributes
├── .gitignore
└── README.md
```

### Quick Start
```r
# Run zero-download R scripts immediately in R 4.3+ / RStudio:
source("r_scripts/02_arima_time_series_forecasting.R")
source("r_scripts/03_heart_disease_decision_tree_rf.R")
source("r_scripts/05_regression_diagnostics_gls.R")
```
```bash
# Run Python unit/hygiene tests and launch the interactive Streamlit Workbench
pip install -r requirements.txt
pytest -v tests/
streamlit run streamlit_app.py
```

---

## 8. Role Attribution & Limitations

- **Role:** Individual Project (MBA Predictive Analytics & Forecasting).
- **Limitations:** Raw third-party Kaggle CSVs are excluded from version control (download links in [data/README.md](data/README.md)); the Streamlit Telco Churn calculator is an illustrative calibrated logistic scorer mirroring verified IBM Telco EDA drivers.
