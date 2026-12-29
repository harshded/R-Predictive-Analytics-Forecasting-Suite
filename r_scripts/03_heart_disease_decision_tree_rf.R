# ==============================================================================
# 03_heart_disease_decision_tree_rf.R
# Decision Tree (rpart) vs. Random Forest Classification
#
# Key Fixes Over Original Lab3 Script:
#   1. Fixed runtime ordering bug: `rf_pred <- predict(...)` is now computed BEFORE
#      calling `confusionMatrix(rf_pred, ...)`.
#   2. Fixed typo `install.ackages("rpart.plot")` and removed `install.packages()`.
#   3. Replaced hardcoded Windows Downloads path with `data/heart.csv` + automatic
#      fallback to R's built-in `airquality` High-Ozone classification task.
# ==============================================================================

suppressPackageStartupMessages({
  library(rpart)
  library(rpart.plot)
  library(randomForest)
  library(caret)
})

out_dir <- file.path("outputs", "tree_rf")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

heart_path <- file.path("data", "heart.csv")

if (file.exists(heart_path)) {
  cat("Loading Heart Disease dataset from:", heart_path, "\n")
  df <- read.csv(heart_path)
  df <- na.omit(df)
  target_col <- "target"
  df[[target_col]] <- factor(df[[target_col]], levels = c(0, 1), labels = c("NoDisease", "Disease"))
  dataset_label <- "Heart Disease (N = 1,025)"
} else {
  cat("data/heart.csv not found; running built-in `airquality` High-Ozone fallback.\n")
  data("airquality")
  df <- na.omit(airquality)
  target_col <- "HighOzone"
  df[[target_col]] <- factor(ifelse(df$Ozone > median(df$Ozone), "High", "Normal"))
  df$Ozone <- NULL  # Drop defining column to prevent target leakage!
  dataset_label <- "AirQuality High-Ozone Classification (Leakage-Free)"
}

# Stratified 70/30 Train-Test Split
set.seed(123)
train_idx <- createDataPartition(df[[target_col]], p = 0.70, list = FALSE)
train_data <- df[train_idx, ]
test_data  <- df[-train_idx, ]

formula_obj <- as.formula(paste(target_col, "~ ."))

# Fit interpretable CART Decision Tree; confusion matrix output benchmarks baseline classification accuracy.
# 1. Decision Tree (CART via rpart) --------------------------------------------
tree_model <- rpart(formula_obj, data = train_data, method = "class")
tree_pred  <- predict(tree_model, newdata = test_data, type = "class")
tree_cm    <- confusionMatrix(tree_pred, test_data[[target_col]])

cat(sprintf("\n=== %s — Decision Tree Accuracy: %.4f ===\n", dataset_label, tree_cm$overall["Accuracy"]))
print(tree_cm$table)

png(file.path(out_dir, "decision_tree.png"), width = 1000, height = 650, res = 120)
rpart.plot(tree_model, main = paste(dataset_label, "— Decision Tree"))
dev.off()

# Train 100-tree Random Forest; higher test accuracy over the single tree shows ensemble variance reduction.
# 2. Random Forest (ntree = 100) -----------------------------------------------
# FIX: Predict `rf_pred` BEFORE calling `confusionMatrix(rf_pred, ...)`
set.seed(123)
rf_model <- randomForest(formula_obj, data = train_data, ntree = 100, importance = TRUE)
rf_pred  <- predict(rf_model, newdata = test_data)
rf_cm    <- confusionMatrix(rf_pred, test_data[[target_col]])

cat(sprintf("\n=== %s — Random Forest Accuracy: %.4f ===\n", dataset_label, rf_cm$overall["Accuracy"]))
print(rf_cm$table)

png(file.path(out_dir, "rf_varimp.png"), width = 900, height = 600, res = 120)
varImpPlot(rf_model, main = paste(dataset_label, "— Random Forest Variable Importance"))
dev.off()
