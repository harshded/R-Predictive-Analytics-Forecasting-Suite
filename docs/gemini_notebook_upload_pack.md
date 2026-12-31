# Gemini NotebookLM Upload Pack — Project #8 (R Predictive Analytics & Forecasting Suite)

Upload the following sanitized files into a dedicated **Gemini NotebookLM** notebook for interview prep and technical walkthroughs:

1. `README.md` — Executive summary, verified results, and 5-module R architecture.
2. `r_scripts/01_telco_churn_classification.R` — Cleaned IBM Telco Churn Logistic Regression vs. Random Forest pipeline (`customerID` leak fixed).
3. `r_scripts/02_arima_time_series_forecasting.R` — ADF stationarity, differencing, `auto.arima()`, and 12-month forecasting on Retail Sales & `AirPassengers`.
4. `r_scripts/03_heart_disease_decision_tree_rf.R` — CART Decision Tree vs. Random Forest (`rf_pred` ordering bug fixed).
5. `r_scripts/04_svm_neuralnet_leakage_free.R` — Target-leakage-free Radial SVM vs. Neural Network with train-only scaling and ROC/AUC.
6. `r_scripts/05_regression_diagnostics_gls.R` — OLS, VIF multicollinearity, Durbin-Watson autocorrelation test, and `nlme::gls(correlation = corAR1())`.

**Do NOT Upload:**
- Raw Kaggle CSV files (`heart.csv`, `StudentsPerformance.csv`, `student-mat.csv`, `temp_data.csv`)
- Excluded toy lab scripts (`Lab4.R`, `Lab7.R`, `LCA3.docx`) or personal course certificates

**Suggested NotebookLM Interview Prompts:**
- *"Walk me through the target leakage bug found in LAB6.R and how dropping math.score + train-only scaling fixed it."*
- *"Why does a Durbin-Watson statistic of 0.95 require GLS AR(1) correction even when R² is 0.9972?"*
- *"How do you handle class imbalance (26.4% churn) when evaluating Logistic Regression vs. Random Forest in R?"*
