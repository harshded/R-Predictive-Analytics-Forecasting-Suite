"""Unit tests & R-script hygiene verification for Project #8."""

from __future__ import annotations

import pathlib
import pytest

from src.predictive_suite import (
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

REPO_ROOT = pathlib.Path(__file__).resolve().parents[1]
R_DIR = REPO_ROOT / "r_scripts"


def test_telco_verified_summary_and_risk_monotonicity() -> None:
    assert TELCO_VERIFIED_SUMMARY["cleaned_rows"] == 7032
    assert TELCO_VERIFIED_SUMMARY["retained_count"] + TELCO_VERIFIED_SUMMARY["churned_count"] == 7032
    assert TELCO_VERIFIED_SUMMARY["churn_rate_pct"] == pytest.approx(26.42, abs=0.02)

    high_risk = score_telco_churn_risk(tenure_months=3, monthly_charges=95.0, contract_type="Month-to-month")
    low_risk = score_telco_churn_risk(tenure_months=60, monthly_charges=45.0, contract_type="Two year", tech_support=True)
    assert high_risk["churn_probability_pct"] > low_risk["churn_probability_pct"]
    assert high_risk["risk_tier"] == "High Risk"
    assert low_risk["risk_tier"] == "Low Risk"

    with pytest.raises(ValueError):
        score_telco_churn_risk(tenure_months=99, monthly_charges=50.0, contract_type="One year")


def test_retail_sales_forecast_bounds_and_series_length() -> None:
    assert len(RETAIL_SALES_34M) == 34
    res = forecast_retail_sales_seasonal(horizon=12)
    assert len(res["forecasts"]) == 12
    assert len(res["diff1"]) == 33
    assert res["residual_sigma"] > 0
    for row in res["forecasts"]:
        assert row["lo_95"] < row["lo_80"] < row["point_forecast"] < row["hi_80"] < row["hi_95"]

    with pytest.raises(ValueError):
        forecast_retail_sales_seasonal(horizon=36)


def test_ols_regression_and_durbin_watson_exact() -> None:
    ols = compute_ols_regression(AD_SPEND_LAKHS, MONTHLY_SALES_LAKHS, predict_x=38.0)
    assert ols["pearson_r"] == pytest.approx(0.9986, abs=1e-3)
    assert ols["r_squared"] > 0.995
    assert 0.0 < ols["durbin_watson"] < 2.0  # positive autocorrelation motivates GLS AR(1)
    assert ols["predicted_y"] > 150.0
    assert compute_durbin_watson([1.0, -1.0, 1.0, -1.0]) > 2.5


def test_r_scripts_bug_fixes_and_leakage_guards() -> None:
    assert len(R_AUDIT_FIXES) == 4

    # 1. Telco Churn script drops customerID
    s1 = (R_DIR / "01_telco_churn_classification.R").read_text(encoding="utf-8")
    assert "telco$customerID <- NULL" in s1

    # 2. ARIMA script includes adf.test, auto.arima, checkresiduals, AirPassengers
    s2 = (R_DIR / "02_arima_time_series_forecasting.R").read_text(encoding="utf-8")
    for token in ("adf.test", "auto.arima", "checkresiduals", "AirPassengers"):
        assert token in s2

    # 3. Tree/RF script defines rf_pred BEFORE confusionMatrix(rf_pred, ...) and has no typo
    s3 = (R_DIR / "03_heart_disease_decision_tree_rf.R").read_text(encoding="utf-8")
    s3_code = "\n".join(line for line in s3.splitlines() if not line.lstrip().startswith("#"))
    assert "install.ackages" not in s3_code
    assert s3_code.index("rf_pred  <- predict(") < s3_code.index("confusionMatrix(rf_pred,")

    # 4. SVM/NN script drops math.score to prevent target leakage
    s4 = (R_DIR / "04_svm_neuralnet_leakage_free.R").read_text(encoding="utf-8")
    assert "students$math.score <- NULL" in s4
    assert "Result ~ reading.score + writing.score" in s4

    # 5. Regression diagnostics includes dwtest, gls(corAR1), vif
    s5 = (R_DIR / "05_regression_diagnostics_gls.R").read_text(encoding="utf-8")
    for token in ("dwtest", "corAR1()", "vif("):
        assert token in s5


def test_sanitization_no_pii_hardcoded_paths_or_raw_csvs() -> None:
    assert list(REPO_ROOT.rglob("*.csv")) == []
    pii_tokens = ["1062241595", "C:/Users/", "C:\\Users\\", "NASSCOM"]
    r_runtime_forbidden = ["install.packages(", "View("]
    for p in REPO_ROOT.rglob("*"):
        if p.is_file() and p.suffix in {".R", ".py", ".md"} and p.name != "test_predictive_suite.py":
            txt = p.read_text(encoding="utf-8", errors="ignore")
            for tok in pii_tokens:
                if tok == "C:/Users/" and p.name == "predictive_suite.py":
                    continue
                assert tok not in txt, f"Forbidden PII/path token '{tok}' found in {p}"
            if p.suffix == ".R":
                code_only = "\n".join(l for l in txt.splitlines() if not l.lstrip().startswith("#"))
                for tok in r_runtime_forbidden:
                    assert tok not in code_only, f"Interactive R call '{tok}' found in executable code of {p}"
