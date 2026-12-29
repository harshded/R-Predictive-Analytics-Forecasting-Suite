# R Predictive Analytics & Forecasting Suite

> **End-to-End Statistical Modeling, Classification, ARIMA Forecasting & Regression Diagnostics in R — with Verified Bug/Leakage Fixes and an Interactive Streamlit Companion**

[![Live Interactive Workbench](https://img.shields.io/badge/Streamlit-Interactive%20Workbench-FF4B4B?logo=streamlit&logoColor=white)](https://r-predictive-analytics-forecasting-suite.streamlit.app)
[![R](https://img.shields.io/badge/R-4.3%2B%20Tidyverse%20%7C%20caret%20%7C%20forecast-276DC3?logo=r&logoColor=white)](r_scripts/)
[![Tests](https://img.shields.io/badge/Pytest-Unit%20%26%20Hygiene%20Tested-0A9EDC?logo=pytest&logoColor=white)](tests/test_predictive_suite.py)

> **Live Interactive Dashboard:** [`Predictive Analytics & Forecasting`](https://r-predictive-analytics-forecasting-suite.streamlit.app)  
---

## Executive Impact & Contribution Highlights (CV / LinkedIn Ready)

- **Refactored** 5 core predictive modeling pipelines in **R** (Telco Churn `N = 7,032`, ARIMA 12-month Retail & `AirPassengers` forecasting, Heart Disease Decision Tree/Random Forest, SVM vs. Neural Net, and OLS/GLS AR(1) diagnostics) into modular, zero-hardcoded-path scripts.
- **Identified & Resolved** 4 critical ML/code defects — including `math.score` target leakage in SVM/NN, `customerID` memorization in Telco `glm()`, runtime prediction ordering in Random Forest, and Durbin-Watson autocorrelation (`DW = 0.95`) via `nlme::gls(corAR1())`.
- **Shipped** a 4-tab **Streamlit Predictive Workbench**, automated `pytest` hygiene guards, and a companion walkthrough notebook ([predictive_analytics_suite.ipynb](notebooks/predictive_analytics_suite.ipynb)).

---

## 1. Overview & Business Problem

Entry-level Data Analysts and Business Analysts are routinely tested on five foundational predictive modeling workflows: **customer churn classification**, **time-series demand forecasting**, **tree-based ensemble modeling**, **SVM/neural network evaluation**, and **classical regression assumption diagnostics**.

This repository consolidates and refactors five R modeling pipelines from MBA Predictive Analytics & Forecasting coursework into clean, reproducible, production-hygiene scripts — paired with an interactive **Streamlit Workbench** (`streamlit_app.py`) so recruiters can inspect forecasts, churn risk drivers, and regression diagnostics directly in the browser.

---

## 2. Five Modular R Pipelines (`r_scripts/`)

| # | Script | Business Problem | Core R Packages | Key Verified Output / Fix |
|---|---|---|---|---|
| **01** | [01_telco_churn_classification.R](r_scripts/01_telco_churn_classification.R) | Telecom Customer Churn (`N = 7,032`, `26.42%` churn) | `dplyr`, `ggplot2`, `caret`, `randomForest`, `pROC` | Dropped `customerID` leak; stratified 70/30 split; added ROC/AUC & F1 |
| **02** | [02_arima_time_series_forecasting.R](r_scripts/02_arima_time_series_forecasting.R) | 34-Month Retail Sales & `AirPassengers` 12-Month Forecasting | `forecast`, `tseries` | ADF non-stationarity (`p = 0.5306`), differencing, `auto.arima()`, `checkresiduals()` |
| **03** | [03_heart_disease_decision_tree_rf.R](r_scripts/03_heart_disease_decision_tree_rf.R) | Heart Disease (`N = 1,025`) / `airquality` Classification | `rpart`, `rpart.plot`, `randomForest`, `caret` | Fixed `rf_pred` ordering bug & package typo; built-in fallback dataset |
| **04** | [04_svm_neuralnet_leakage_free.R](r_scripts/04_svm_neuralnet_leakage_free.R) | Student Math Pass/Fail: Radial SVM vs. Neural Net | `e1071`, `neuralnet`, `pROC` | **Fixed target leakage** (dropped `math.score`); train-only Min-Max scaling |
| **05** | [05_regression_diagnostics_gls.R](r_scripts/05_regression_diagnostics_gls.R) | Ad Spend vs. Monthly Sales OLS, VIF & Autocorrelation | `lmtest`, `nlme`, `car` | Exact OLS (`r = 0.9986`, `DW = 0.95`) → corrected with `gls(correlation = corAR1())` |

---

## 3. Visual Highlights

### Telco Churn Class Imbalance & Key Risk Drivers
![Telco Churn Drivers](assets/charts/01_telco_churn_drivers.png)

### Monthly Retail Sales — 34-Month History & 12-Month Forecast
![Retail Sales Forecast](assets/charts/02_retail_sales_arima_forecast.png)

### ML Hygiene & Code Audit Scorecard (4 Defects Resolved)
![ML Bug and Leakage Audit](assets/charts/03_ml_bug_and_leakage_audit.png)

### OLS Regression Fit & Serial Residual Pattern (GLS AR(1) Motivation)
![OLS Regression Diagnostics](assets/charts/04_ols_regression_diagnostics.png)

---

## 4. Repository Structure

```text
08-r-predictive-analytics-forecasting-suite/
├── r_scripts/
│   ├── 01_telco_churn_classification.R
│   ├── 02_arima_time_series_forecasting.R
│   ├── 03_heart_disease_decision_tree_rf.R
│   ├── 04_svm_neuralnet_leakage_free.R
│   └── 05_regression_diagnostics_gls.R
├── src/
│   ├── __init__.py
│   └── predictive_suite.py              # Pure-Python analytical mirror for web app & tests
├── streamlit_app.py                     # 4-tab interactive Predictive Analytics Workbench
├── tests/
│   └── test_predictive_suite.py         # Pytest math, R-script bug-fix & PII/path guards
├── scripts/
│   └── generate_charts.ps1              # Publication-grade PNG chart generator
├── assets/charts/                       # 4 verified analytical charts (1280x720 PNG)
├── data/README.md                       # Official Kaggle / UCI dataset download links
├── docs/gemini_notebook_upload_pack.md  # NotebookLM interview prep pack
├── requirements.txt
└── .gitignore
```

---

## 5. Quick Start

### Run R Scripts (R 4.3+ / RStudio)
```r
# Zero-download reproducible scripts (run immediately):
source("r_scripts/02_arima_time_series_forecasting.R")
source("r_scripts/03_heart_disease_decision_tree_rf.R")
source("r_scripts/05_regression_diagnostics_gls.R")
```
For Telco Churn (`01`) and Student Performance (`04`), follow the Kaggle download links in [data/README.md](data/README.md).

### Run Python Tests & Interactive Streamlit Workbench
```bash
pip install -r requirements.txt
pytest -v tests/
streamlit run streamlit_app.py
```

---

## 6. Role Attribution & Limitations
- **Role:** Individual Project (MBA Predictive Analytics & Forecasting Coursework).
- **Limitations:** Raw third-party Kaggle CSVs are excluded from version control (linked via [data/README.md](data/README.md)); the Streamlit Telco Churn risk calculator is an illustrative calibrated logistic scorer mirroring the verified IBM Telco EDA drivers rather than a production telecom deployment.