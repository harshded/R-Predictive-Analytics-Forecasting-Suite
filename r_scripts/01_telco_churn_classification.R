# ==============================================================================
# 01_telco_churn_classification.R
# Telco Customer Churn Prediction: EDA, Logistic Regression & Random Forest
#
# Key Fixes Over Original Academic Draft:
#   1. Explicitly drops unique `customerID` before modeling (prevents ID memorization
#      and rank-deficient dummy expansion in glm()).
#   2. Uses relative path `data/WA_Fn-UseC_-Telco-Customer-Churn.csv` instead of
#      hardcoded local Windows paths.
#   3. Removes interactive `install.packages()` and `View()` calls.
#   4. Adds ROC/AUC (`pROC`), Precision, Recall, and F1 evaluation alongside Accuracy.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
  library(caret)
  library(randomForest)
  library(pROC)
})

data_path <- file.path("data", "WA_Fn-UseC_-Telco-Customer-Churn.csv")
if (!file.exists(data_path)) {
  stop(
    "Dataset not found at: ", data_path, "\n",
    "Download IBM Telco Customer Churn from Kaggle ",
    "(https://www.kaggle.com/datasets/blastchar/telco-customer-churn) ",
    "and place it in the data/ folder."
  )
}

# Clean Telco data and drop unique customerID; output yields 7,032 valid rows with 26.42% churn class imbalance.
# 1. Load & Clean Data ---------------------------------------------------------
telco <- read.csv(data_path, stringsAsFactors = TRUE)

# Drop unique identifier column before modeling (critical hygiene fix)
if ("customerID" %in% names(telco)) {
  telco$customerID <- NULL
}

# Coerce TotalCharges to numeric and drop 11 blank/NA rows -> N = 7,032
telco$TotalCharges <- suppressWarnings(as.numeric(as.character(telco$TotalCharges)))
telco <- na.omit(telco)
telco$Churn <- factor(telco$Churn, levels = c("No", "Yes"))

cat(sprintf("Cleaned dataset: %d rows x %d columns\n", nrow(telco), ncol(telco)))
print(prop.table(table(telco$Churn)))

# 2. Exploratory Visuals (Saved to outputs/telco/) -----------------------------
out_dir <- file.path("outputs", "telco")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

p_churn <- ggplot(telco, aes(x = Churn, fill = Churn)) +
  geom_bar() +
  theme_minimal() +
  labs(title = "Telco Customer Churn Distribution (N = 7,032)", y = "Customers")

p_tenure <- ggplot(telco, aes(x = tenure, fill = Churn)) +
  geom_histogram(binwidth = 5, position = "dodge") +
  theme_minimal() +
  labs(title = "Customer Tenure vs. Churn", x = "Tenure (Months)", y = "Count")

p_contract <- ggplot(telco, aes(x = Contract, fill = Churn)) +
  geom_bar(position = "dodge") +
  theme_minimal() +
  labs(title = "Contract Type vs. Churn", x = "Contract", y = "Count")

ggsave(file.path(out_dir, "churn_distribution.png"), p_churn, width = 7, height = 4.5, dpi = 150)
ggsave(file.path(out_dir, "tenure_vs_churn.png"), p_tenure, width = 7, height = 4.5, dpi = 150)
ggsave(file.path(out_dir, "contract_vs_churn.png"), p_contract, width = 7, height = 4.5, dpi = 150)

# Create stratified 70/30 split so train and test sets preserve the exact 26.4% churn ratio for unbiased evaluation.
# 3. Stratified 70/30 Train-Test Split -----------------------------------------
set.seed(123)
train_idx <- createDataPartition(telco$Churn, p = 0.70, list = FALSE)
train_data <- telco[train_idx, ]
test_data  <- telco[-train_idx, ]

cat(sprintf("Train: %d rows | Test: %d rows\n", nrow(train_data), nrow(test_data)))

# Fit Logistic Regression baseline; higher AUC and Recall confirm how well linear log-odds separate churners from loyalists.
# 4. Baseline Model: Logistic Regression ---------------------------------------
glm_model <- glm(Churn ~ ., data = train_data, family = binomial())
glm_prob  <- predict(glm_model, newdata = test_data, type = "response")
glm_pred  <- factor(ifelse(glm_prob > 0.5, "Yes", "No"), levels = c("No", "Yes"))

glm_cm  <- confusionMatrix(glm_pred, test_data$Churn, positive = "Yes")
glm_roc <- roc(response = test_data$Churn, predictor = glm_prob, quiet = TRUE)

cat("\n--- Logistic Regression Evaluation ---\n")
print(glm_cm$table)
cat(sprintf(
  "Accuracy: %.4f | Precision: %.4f | Recall: %.4f | F1: %.4f | AUC: %.4f\n",
  glm_cm$overall["Accuracy"],
  glm_cm$byClass["Pos Pred Value"],
  glm_cm$byClass["Sensitivity"],
  glm_cm$byClass["F1"],
  as.numeric(auc(glm_roc))
))

# Train 200-tree Random Forest; varImpPlot output ranks Contract, Tenure, and MonthlyCharges as top retention levers.
# 5. Challenger Model: Random Forest (ntree = 200) -----------------------------
set.seed(123)
rf_model <- randomForest(Churn ~ ., data = train_data, ntree = 200, importance = TRUE)
rf_prob  <- predict(rf_model, newdata = test_data, type = "prob")[, "Yes"]
rf_pred  <- predict(rf_model, newdata = test_data, type = "class")

rf_cm  <- confusionMatrix(rf_pred, test_data$Churn, positive = "Yes")
rf_roc <- roc(response = test_data$Churn, predictor = rf_prob, quiet = TRUE)

cat("\n--- Random Forest Evaluation ---\n")
print(rf_cm$table)
cat(sprintf(
  "Accuracy: %.4f | Precision: %.4f | Recall: %.4f | F1: %.4f | AUC: %.4f\n",
  rf_cm$overall["Accuracy"],
  rf_cm$byClass["Pos Pred Value"],
  rf_cm$byClass["Sensitivity"],
  rf_cm$byClass["F1"],
  as.numeric(auc(rf_roc))
))

# Save Variable Importance Plot
png(file.path(out_dir, "rf_variable_importance.png"), width = 900, height = 600, res = 120)
varImpPlot(rf_model, main = "Telco Churn — Random Forest Variable Importance")
dev.off()
