# Dataset Download Instructions

Raw third-party Kaggle/UCI CSV files are intentionally omitted from this repository to keep the repo lightweight and respect external dataset licenses.

| Script | Dataset | Official Source | Expected Local Path |
|---|---|---|---|
| `r_scripts/01_telco_churn_classification.R` | IBM Telco Customer Churn (`7,043` rows, `21` cols) | [Kaggle: blastchar/telco-customer-churn](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) | `data/WA_Fn-UseC_-Telco-Customer-Churn.csv` |
| `r_scripts/02_arima_time_series_forecasting.R` | Retail Sales (`34` months) + built-in `AirPassengers` (`144` months) | Embedded / R `datasets` package | *No download required* |
| `r_scripts/03_heart_disease_decision_tree_rf.R` | Heart Disease (`1,025` rows) or built-in `airquality` fallback | [Kaggle: johnsmith88/heart-disease-dataset](https://www.kaggle.com/datasets/johnsmith88/heart-disease-dataset) | `data/heart.csv` *(optional; auto-falls back to `airquality`)* |
| `r_scripts/04_svm_neuralnet_leakage_free.R` | Students Performance in Exams (`1,000` rows) | [Kaggle: spscientist/students-performance-in-exams](https://www.kaggle.com/datasets/spscientist/students-performance-in-exams) | `data/StudentsPerformance.csv` |
| `r_scripts/05_regression_diagnostics_gls.R` | Advertising Spend vs. Monthly Sales (`10` obs) + Student Math (`395` rows, optional) | Embedded + [UCI Student Performance](https://archive.ics.uci.edu/dataset/320/student+performance) | `data/student-mat.csv` *(optional)* |
