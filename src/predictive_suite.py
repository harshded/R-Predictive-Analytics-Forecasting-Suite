"""Reproducible Python Mirror for the R Predictive Analytics & Forecasting Suite.

Provides pure-stdlib quantitative functions powering the interactive Streamlit
workbench and automated pytest verification without requiring external R or
proprietary CSV dependencies in web deployments.
"""

from __future__ import annotations

import math
from typing import Any, Dict, List, Sequence

# ---------------------------------------------------------------------------
# 1. Verified Telco Customer Churn Baseline (IBM / Kaggle, N = 7,032 cleaned)
# ---------------------------------------------------------------------------

TELCO_VERIFIED_SUMMARY: Dict[str, Any] = {
    "raw_rows": 7043,
    "cleaned_rows": 7032,
    "dropped_na_total_charges": 11,
    "retained_count": 5174,
    "churned_count": 1858,
    "churn_rate_pct": round(1858 / 7032 * 100.0, 2),  # 26.42%
    "train_rows_70pct": 4922,
    "test_rows_30pct": 2110,
    "reported_glm_accuracy_pct": 83.0,
    "reported_rf_accuracy_pct": 88.0,
    "key_drivers": [
        {"driver": "Month-to-Month Contract", "direction": "Increases Churn Risk", "action": "Offer 1-year contract migration discounts"},
        {"driver": "Low Tenure (< 12 Months)", "direction": "Increases Churn Risk", "action": "Trigger 90-day onboarding & concierge check-ins"},
        {"driver": "High Monthly Charges (> $70)", "direction": "Increases Churn Risk", "action": "Bundle value-added security/support tiers"},
    ],
}

# ---------------------------------------------------------------------------
# 2. Exact 34-Month Retail Sales Series from Lab5.R (INR Lakhs, Jan 2022+)
# ---------------------------------------------------------------------------

RETAIL_SALES_34M: List[float] = [
    120.0, 135.0, 150.0, 160.0, 170.0, 190.0, 210.0, 220.0, 200.0, 230.0, 260.0, 300.0,
    210.0, 225.0, 265.0, 285.0, 305.0, 315.0, 295.0, 330.0, 360.0, 420.0,
    240.0, 260.0, 275.0, 290.0, 305.0, 325.0, 345.0, 355.0, 335.0, 370.0, 410.0, 480.0,
]

# ---------------------------------------------------------------------------
# 3. Exact 10-Point Advertising Spend vs. Monthly Sales from Sales_data.R
# ---------------------------------------------------------------------------

AD_SPEND_LAKHS: List[float] = [5.0, 8.0, 10.0, 12.0, 15.0, 18.0, 20.0, 22.0, 25.0, 30.0]
MONTHLY_SALES_LAKHS: List[float] = [52.0, 60.0, 65.0, 72.0, 80.0, 90.0, 96.0, 105.0, 115.0, 130.0]

# ---------------------------------------------------------------------------
# 4. Structured ML Hygiene & R Bug-Fix Audit Log
# ---------------------------------------------------------------------------

R_AUDIT_FIXES: List[Dict[str, str]] = [
    {
        "script": "01_telco_churn_classification.R (from PAF_CCA2.docx)",
        "issue_found": "Unique `customerID` retained in `glm(Churn ~ .)` causing rank-deficient ID memorization.",
        "fix_applied": "Explicitly dropped `customerID` before train/test split and added ROC/AUC + Precision/Recall/F1.",
        "severity": "Critical",
    },
    {
        "script": "04_svm_neuralnet_leakage_free.R (from LAB6.R)",
        "issue_found": "Target leakage: `math score` kept as predictor for `Result = ifelse(math score >= 40, 1, 0)`.",
        "fix_applied": "Dropped `math.score` prior to training SVM & Neural Net; fitted Min-Max scaling on train split only.",
        "severity": "Critical",
    },
    {
        "script": "03_heart_disease_decision_tree_rf.R (from Lab3)",
        "issue_found": "`confusionMatrix(rf_pred, ...)` called before defining `rf_pred`, plus typo `install.ackages(...)`.",
        "fix_applied": "Reordered `rf_pred <- predict(...)` prior to evaluation, fixed typo, and added built-in `airquality` fallback.",
        "severity": "High",
    },
    {
        "script": "All 5 R Scripts (Repo Hygiene)",
        "issue_found": "Hardcoded Windows paths (`C:/Users/...`), `install.packages()`, `View()`, and 20-row toy fraud script (`Lab7.R` dot typo).",
        "fix_applied": "Standardized relative `data/` paths, removed interactive calls, excluded toy `Lab4/Lab7` scripts, and stripped academic PII.",
        "severity": "Medium",
    },
]


# ---------------------------------------------------------------------------
# Quantitative Functions
# ---------------------------------------------------------------------------


# Score customer churn probability; higher percentages flag short-tenure, high-bill, month-to-month accounts for retention outreach.
def score_telco_churn_risk(
    tenure_months: int,
    monthly_charges: float,
    contract_type: str,
    paperless_billing: bool = True,
    tech_support: bool = False,
) -> Dict[str, Any]:
    """Illustrative calibrated logistic churn-risk scorer reflecting verified IBM Telco EDA drivers."""
    if not 0 <= tenure_months <= 72:
        raise ValueError("tenure_months must be between 0 and 72.")
    if not 18.0 <= monthly_charges <= 130.0:
        raise ValueError("monthly_charges must be between 18 and 130.")
    contract_effects = {
        "Month-to-month": 0.95,
        "One year": -0.65,
        "Two year": -1.45,
    }
    if contract_type not in contract_effects:
        raise ValueError(f"Unsupported contract_type: {contract_type}")

    logit = (
        -1.35
        - 0.045 * tenure_months
        + 0.022 * (monthly_charges - 50.0)
        + contract_effects[contract_type]
        + (0.32 if paperless_billing else 0.0)
        + (-0.42 if tech_support else 0.0)
    )
    prob = 1.0 / (1.0 + math.exp(-logit))
    tier = "High Risk" if prob >= 0.50 else ("Moderate Risk" if prob >= 0.25 else "Low Risk")
    return {
        "churn_probability_pct": round(prob * 100.0, 2),
        "risk_tier": tier,
        "logit": round(logit, 4),
    }


# Project future monthly sales with 80%/95% intervals; wider bands at longer horizons indicate rising forecast uncertainty.
def forecast_retail_sales_seasonal(
    series: Sequence[float] = RETAIL_SALES_34M,
    horizon: int = 12,
    alpha: float = 0.45,
    beta: float = 0.20,
) -> Dict[str, Any]:
    """Holt's Linear Trend forecast with residual-calibrated 80% / 95% prediction intervals."""
    if len(series) < 6:
        raise ValueError("Time series must contain at least 6 observations.")
    if not 1 <= horizon <= 24:
        raise ValueError("Forecast horizon must be between 1 and 24 months.")

    vals = [float(v) for v in series]
    level = vals[0]
    trend = vals[1] - vals[0]
    fitted: List[float] = [vals[0]]
    residuals: List[float] = [0.0]

    for y in vals[1:]:
        pred = level + trend
        fitted.append(round(pred, 2))
        residuals.append(y - pred)
        prev_level = level
        level = alpha * y + (1.0 - alpha) * pred
        trend = beta * (level - prev_level) + (1.0 - beta) * trend

    # Residual standard error (ddof=2)
    sse = sum(r * r for r in residuals[1:])
    sigma = math.sqrt(sse / max(1, len(vals) - 2))

    # First-order differenced series for stationarity inspection
    diff1 = [round(vals[i] - vals[i - 1], 2) for i in range(1, len(vals))]

    forecasts: List[Dict[str, float]] = []
    for h in range(1, horizon + 1):
        pt = level + h * trend
        se_h = sigma * math.sqrt(h)
        forecasts.append(
            {
                "horizon_month": float(h),
                "point_forecast": round(pt, 2),
                "lo_80": round(pt - 1.2816 * se_h, 2),
                "hi_80": round(pt + 1.2816 * se_h, 2),
                "lo_95": round(pt - 1.96 * se_h, 2),
                "hi_95": round(pt + 1.96 * se_h, 2),
            }
        )

    return {
        "n_obs": len(vals),
        "last_actual": vals[-1],
        "fitted": fitted,
        "residuals": [round(r, 2) for r in residuals],
        "diff1": diff1,
        "residual_sigma": round(sigma, 2),
        "forecasts": forecasts,
    }


def compute_durbin_watson(residuals: Sequence[float]) -> float:
    """Compute exact Durbin-Watson test statistic: sum((e_t - e_{t-1})^2) / sum(e_t^2)."""
    if len(residuals) < 3:
        raise ValueError("At least 3 residuals are required for Durbin-Watson.")
    denom = sum(e * e for e in residuals)
    if denom == 0:
        return 2.0
    num = sum((residuals[i] - residuals[i - 1]) ** 2 for i in range(1, len(residuals)))
    return num / denom


# Fit OLS sales trend and Durbin-Watson test; DW < 2.0 (0.95) signals positive serial correlation requiring GLS AR(1) correction.
def compute_ols_regression(
    x: Sequence[float] = AD_SPEND_LAKHS,
    y: Sequence[float] = MONTHLY_SALES_LAKHS,
    predict_x: float = 38.0,
) -> Dict[str, Any]:
    """Fit exact OLS y = intercept + slope * x with R^2, Pearson r, residuals & Durbin-Watson."""
    if len(x) != len(y) or len(x) < 3:
        raise ValueError("x and y must have equal length >= 3.")
    n = len(x)
    mx = sum(x) / n
    my = sum(y) / n
    sxx = sum((a - mx) ** 2 for a in x)
    syy = sum((b - my) ** 2 for b in y)
    sxy = sum((a - mx) * (b - my) for a, b in zip(x, y))
    if sxx == 0 or syy == 0:
        raise ValueError("Input vectors must have non-zero variance.")

    slope = sxy / sxx
    intercept = my - slope * mx
    r = sxy / math.sqrt(sxx * syy)
    fitted = [intercept + slope * a for a in x]
    residuals = [b - f for b, f in zip(y, fitted)]
    dw = compute_durbin_watson(residuals)

    # Lag-1 autocorrelation of residuals (AR(1) rho estimate for GLS context)
    e_prev = residuals[:-1]
    e_curr = residuals[1:]
    rho_den = sum(e * e for e in e_prev)
    rho_ar1 = sum(a * b for a, b in zip(e_prev, e_curr)) / rho_den if rho_den > 0 else 0.0

    return {
        "n": n,
        "intercept": round(intercept, 4),
        "slope": round(slope, 4),
        "pearson_r": round(r, 6),
        "r_squared": round(r * r, 6),
        "durbin_watson": round(dw, 4),
        "ar1_rho": round(rho_ar1, 4),
        "fitted": [round(v, 3) for v in fitted],
        "residuals": [round(v, 3) for v in residuals],
        "predict_x": predict_x,
        "predicted_y": round(intercept + slope * predict_x, 2),
    }


if __name__ == "__main__":
    ols = compute_ols_regression()
    fc = forecast_retail_sales_seasonal(horizon=12)
    risk = score_telco_churn_risk(tenure_months=4, monthly_charges=92.0, contract_type="Month-to-month")
    print("OLS Diagnostics:", {k: ols[k] for k in ("intercept", "slope", "pearson_r", "r_squared", "durbin_watson", "predicted_y")})
    print("12-Month Retail Forecast (Month 12):", fc["forecasts"][-1])
    print("High-Risk Telco Profile:", risk)
