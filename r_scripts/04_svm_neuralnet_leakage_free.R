# ==============================================================================
# 04_svm_neuralnet_leakage_free.R
# SVM vs. Neural Network Model Evaluation (Target Leakage Fixed)
#
# Critical Fix Over Original LAB6.R:
#   - Original LAB6.R defined `Result <- ifelse(math.score >= 40, 1, 0)` and then
#     KEPT `math.score` inside `svm(Result ~ .)` and `neuralnet(Result ~ math.score + ...)`,
#     causing 100% artificial target leakage.
#   - This script strictly removes `math.score` before training both models and
#     computes Min-Max scaling bounds strictly from the training split (zero test leakage).
# ==============================================================================

suppressPackageStartupMessages({
  library(e1071)
  library(neuralnet)
  library(pROC)
})

data_path <- file.path("data", "StudentsPerformance.csv")
if (!file.exists(data_path)) {
  stop(
    "Dataset not found at: ", data_path, "\n",
    "Download Students Performance in Exams from Kaggle ",
    "(https://www.kaggle.com/datasets/spscientist/students-performance-in-exams) ",
    "and place it in the data/ folder."
  )
}

# 1. Load & Create Binary Target Without Leakage -------------------------------
students <- read.csv(data_path, stringsAsFactors = TRUE)
names(students) <- make.names(names(students))

# Target: Math Pass (>= 40) vs. Fail (< 40)
students$Result <- factor(ifelse(students$math.score >= 40, 1, 0), levels = c(0, 1))

# CRITICAL FIX: Drop the defining column `math.score` so models cannot cheat!
# Drop defining math.score column to prevent target leakage; ensures reported accuracy reflects real generalization.
students$math.score <- NULL

# 2. 70/30 Train-Test Split ----------------------------------------------------
set.seed(123)
train_idx <- sample(seq_len(nrow(students)), size = floor(0.70 * nrow(students)))
train_df  <- students[train_idx, ]
test_df   <- students[-train_idx, ]

# 3. Radial SVM Classifier (Probability Output for ROC/AUC) --------------------
# Train Radial SVM classifier; ROC-AUC output measures true discriminative power without leaked features.
svm_model <- svm(Result ~ ., data = train_df, kernel = "radial", probability = TRUE)
svm_pred  <- predict(svm_model, newdata = test_df, probability = TRUE)
svm_probs <- attr(svm_pred, "probabilities")[, "1"]

svm_acc <- mean(svm_pred == test_df$Result)
svm_auc <- as.numeric(auc(roc(response = test_df$Result, predictor = svm_probs, quiet = TRUE)))

cat("\n--- Leakage-Free Radial SVM (Predictors exclude math.score) ---\n")
print(table(Predicted = svm_pred, Actual = test_df$Result))
cat(sprintf("SVM Accuracy: %.4f | ROC-AUC: %.4f\n", svm_acc, svm_auc))

# 4. Neural Network (Train-Only Min-Max Scaling on reading + writing scores) ---
num_cols <- c("reading.score", "writing.score")
train_mins <- sapply(train_df[, num_cols], min)
train_maxs <- sapply(train_df[, num_cols], max)

scale_with_train_bounds <- function(df_in, mins, maxs) {
  out <- df_in[, names(mins), drop = FALSE]
  for (col in names(mins)) {
    denom <- maxs[[col]] - mins[[col]]
    out[[col]] <- if (denom == 0) 0 else (out[[col]] - mins[[col]]) / denom
  }
  out
}

train_nn <- scale_with_train_bounds(train_df, train_mins, train_maxs)
train_nn$Result <- as.numeric(as.character(train_df$Result))

test_nn <- scale_with_train_bounds(test_df, train_mins, train_maxs)
test_nn$Result <- as.numeric(as.character(test_df$Result))

set.seed(123)
# Train 3-node Neural Net on train-only scaled scores; comparing AUC against SVM reveals which model generalizes better.
nn_model <- neuralnet(
  Result ~ reading.score + writing.score,
  data = train_nn,
  hidden = 3,
  linear.output = FALSE
)

nn_probs <- as.numeric(predict(nn_model, test_nn[, num_cols]))
nn_class <- ifelse(nn_probs > 0.5, 1, 0)
nn_acc   <- mean(nn_class == test_nn$Result)
nn_auc   <- as.numeric(auc(roc(response = test_nn$Result, predictor = nn_probs, quiet = TRUE)))

cat("\n--- Leakage-Free Neural Network (hidden = 3, reading + writing only) ---\n")
print(table(Predicted = nn_class, Actual = test_nn$Result))
cat(sprintf("Neural Net Accuracy: %.4f | ROC-AUC: %.4f\n", nn_acc, nn_auc))
