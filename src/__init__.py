"""Python analytical mirror for the R Predictive Analytics & Forecasting Suite."""

from .predictive_suite import (
    AD_SPEND_LAKHS,
    MONTHLY_SALES_LAKHS,
    RETAIL_SALES_34M,
    R_AUDIT_FIXES,
    TELCO_VERIFIED_SUMMARY,
    compute_durbin_watson,
    compute_ols_regression,
    forecast_retail_sales_seasonal,
    score_telco_churn_risk,
)

__all__ = [
    "AD_SPEND_LAKHS",
    "MONTHLY_SALES_LAKHS",
    "RETAIL_SALES_34M",
    "R_AUDIT_FIXES",
    "TELCO_VERIFIED_SUMMARY",
    "compute_durbin_watson",
    "compute_ols_regression",
    "forecast_retail_sales_seasonal",
    "score_telco_churn_risk",
]
