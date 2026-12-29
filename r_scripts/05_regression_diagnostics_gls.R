# ==============================================================================
# 05_regression_diagnostics_gls.R
# Classical OLS Diagnostics, Durbin-Watson Test, GLS AR(1) Correction & VIF
#
# Combines cleaned logic from `Sales_data.R` and `LCA1` with zero hardcoded paths.
# ==============================================================================

suppressPackageStartupMessages({
  library(lmtest)
  library(nlme)
  library(car)
})

out_dir <- file.path("outputs", "regression")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# Part 1: Advertising Spend vs. Monthly Sales — OLS vs. GLS AR(1)
# ------------------------------------------------------------------------------
sales_df <- data.frame(
  advertising_spend = c(5, 8, 10, 12, 15, 18, 20, 22, 25, 30),
  monthly_sales     = c(52, 60, 65, 72, 80, 90, 96, 105, 115, 130)
)

r_val <- cor(sales_df$advertising_spend, sales_df$monthly_sales)
# Fit OLS regression (r = 0.9986, R^2 = 0.9972); slope ~3.18 suggests each Rs 1L ad spend lifts sales by ~Rs 3.18L.
ols_model <- lm(monthly_sales ~ advertising_spend, data = sales_df)
pred_38 <- predict(ols_model, newdata = data.frame(advertising_spend = 38))

cat(sprintf("Pearson r (Ad Spend vs. Sales): %.6f\n", r_val))
print(summary(ols_model))
cat(sprintf("Predicted Monthly Sales at Ad Spend = 38 Lakhs: %.2f Lakhs\n", pred_38))

# Assumption Check: Independence of Errors (Durbin-Watson Test)
# Run Durbin-Watson test; DW = 0.95 (< 2.0) confirms positively autocorrelated residuals that bias standard OLS errors.
dw_res <- dwtest(ols_model)
cat("\n--- Durbin-Watson Autocorrelation Test ---\n")
print(dw_res)

# Correction via Generalized Least Squares with AR(1) Error Structure
# Fit GLS with AR(1) error structure; produces autocorrelation-consistent standard errors and reliable significance tests.
gls_model <- gls(monthly_sales ~ advertising_spend, correlation = corAR1(), data = sales_df)
cat("\n--- GLS AR(1) Corrected Model ---\n")
print(summary(gls_model))

# Save Diagnostic Plots (Residuals vs Fitted + Q-Q Normality)
png(file.path(out_dir, "ols_diagnostics.png"), width = 1000, height = 500, res = 120)
par(mfrow = c(1, 2))
plot(
  ols_model$fitted.values, ols_model$residuals,
  main = "Residuals vs. Fitted Values",
  xlab = "Fitted Values", ylab = "Residuals", pch = 16, col = "#1D4ED8"
)
abline(h = 0, lty = 2, col = "#DC2626")
qqnorm(ols_model$residuals, main = "Normal Q-Q Plot of Residuals", pch = 16, col = "#0D9488")
qqline(ols_model$residuals, col = "#DC2626", lwd = 2)
dev.off()

# ------------------------------------------------------------------------------
# Part 2: Optional Multicollinearity (VIF) & Logistic Regression on Student Math
# ------------------------------------------------------------------------------
student_path <- file.path("data", "student-mat.csv")
if (file.exists(student_path)) {
  student_df <- read.csv(student_path)
  mlr_model <- lm(G3 ~ studytime + age + absences + G1 + G2, data = student_df)
  cat("\n--- Student Math MLR VIF Diagnostics ---\n")
  print(vif(mlr_model))

  student_df$Pass <- ifelse(student_df$G3 >= 10, 1, 0)
  log_model <- glm(Pass ~ studytime + absences + age + G1 + G2 + failures,
                   data = student_df, family = binomial())
  print(summary(log_model))
} else {
  cat("\nNote: Place UCI student-mat.csv in data/ to also run the MLR VIF & Logistic module.\n")
}
