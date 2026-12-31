"""Interactive Companion Workbench for the R Predictive Analytics & Forecasting Suite."""

from __future__ import annotations

import pandas as pd
import plotly.graph_objects as go
import streamlit as st

from src.predictive_suite import (
    AD_SPEND_LAKHS,
    MONTHLY_SALES_LAKHS,
    RETAIL_SALES_34M,
    R_AUDIT_FIXES,
    TELCO_VERIFIED_SUMMARY,
    compute_ols_regression,
    forecast_retail_sales_seasonal,
    score_telco_churn_risk,
)

st.set_page_config(
    page_title="R Predictive Analytics & Forecasting Suite",
    page_icon="🔬",
    layout="wide",
    initial_sidebar_state="expanded",
)

NAVY = "#1D4ED8"
TEAL = "#0D9488"
RED = "#DC2626"

with st.sidebar:
    st.title("🔬 Predictive Suite")
    st.caption("R ML, Time-Series ARIMA & Regression Diagnostics")
    st.divider()
    st.markdown(
        """
        **5 Production-Cleaned R Scripts:**
        1. `01_telco_churn_classification.R`
        2. `02_arima_time_series_forecasting.R`
        3. `03_heart_disease_decision_tree_rf.R`
        4. `04_svm_neuralnet_leakage_free.R`
        5. `05_regression_diagnostics_gls.R`
        """
    )
    st.info(
        "This Streamlit companion provides an interactive browser view of the "
        "verified datasets, forecasts, diagnostics, and bug/leakage fixes."
    )
    st.divider()
    st.caption("Role: Individual Project (MBA Predictive Analytics & Forecasting)")

st.title("R Predictive Analytics & Forecasting Suite")
st.caption(
    "Telco Churn Classification | ARIMA 12-Month Forecasting | Decision Tree & Random Forest | "
    "Leakage-Free SVM & Neural Net | OLS vs. GLS AR(1) Diagnostics"
)

k1, k2, k3, k4 = st.columns(4)
k1.metric(
    "Telco Churn Cohort",
    f"{TELCO_VERIFIED_SUMMARY['cleaned_rows']:,}",
    f"{TELCO_VERIFIED_SUMMARY['churn_rate_pct']}% Churn Rate",
    help="Cleaned IBM Telco customer records analyzed across contract type, tenure, and monthly charges.",
)
k2.metric(
    "Retail Sales History",
    "34 Months",
    "₹120L → ₹480L Peak",
    help="Monthly retail sales series used for ADF stationarity testing and 12-month ARIMA forecasting.",
)
k3.metric(
    "R Code/ML Bugs Fixed",
    "4 Verified",
    "Target Leakage + ID Leak + Runtime",
    help="Number of modeling and code-hygiene defects audited and resolved across the 5 R scripts.",
)
k4.metric(
    "OLS Ad-Spend Fit (r)",
    f"{compute_ols_regression()['pearson_r']:.4f}",
    f"DW = {compute_ols_regression()['durbin_watson']:.2f}",
    help="Strong linear fit between ad spend and sales, with Durbin-Watson < 2.0 signaling serial correlation fixed via GLS AR(1).",
)

with st.expander("Quick Guide: How to Use This Workbench & Key Concepts Explained", expanded=False):
    st.markdown(
        """
        **How to navigate this workbench:**
        - **Tab 1 (Churn Simulator):** Adjust customer tenure, monthly bill, and contract type to estimate churn risk.
        - **Tab 2 (Retail Forecast):** Change the forecast horizon (`3–24` months) to inspect projected sales and 95% confidence bands.
        - **Tab 3 (ML Hygiene Audit):** Review the 4 real leakage and runtime bugs caught and fixed in the R scripts.
        - **Tab 4 (OLS vs. GLS):** Test ad-spend sales predictions and inspect why residual patterns require GLS AR(1).

        **Key concepts in plain English:**
        - **Target Leakage:** Accidentally leaving the answer key inside model predictors—creating fake ~100% accuracy that fails on new data.
        - **ARIMA & Stationarity (ADF Test):** Checks whether a time series drifts over time and removes trend/seasonality to generate reliable multi-month forecasts.
        - **Durbin-Watson (DW) & GLS AR(1):** `DW` near `2.0` means clean, independent errors; `DW < 1.5` signals repeating residual patterns that Generalized Least Squares (`corAR1`) corrects.
        """
    )

st.divider()

tab1, tab2, tab3, tab4 = st.tabs(
    [
        "1. Telco Churn Risk Simulator",
        "2. Retail Sales Forecast Explorer",
        "3. ML Hygiene & Leakage Audit",
        "4. OLS vs. GLS AR(1) Diagnostics",
    ]
)

# --- TAB 1: Telco Churn ---
with tab1:
    st.caption(
        "What this view shows: Interactive churn risk scorer calibrated to the 7,032-customer IBM Telco dataset alongside the verified class split and top churn drivers."
    )
    c_left, c_right = st.columns([1.0, 1.2])
    with c_left:
        st.subheader("Interactive Customer Churn Risk Scorer")
        tenure = st.slider("Customer Tenure (Months)", 0, 72, 6)
        charges = st.slider("Monthly Charges ($)", 18.0, 125.0, 85.0, step=1.0)
        contract = st.selectbox("Contract Type", ["Month-to-month", "One year", "Two year"])
        paperless = st.checkbox("Paperless Billing", value=True)
        tech_sup = st.checkbox("Tech Support Add-on", value=False)

        risk = score_telco_churn_risk(tenure, charges, contract, paperless, tech_sup)
        st.metric(
            "Estimated Churn Probability",
            f"{risk['churn_probability_pct']:.1f}%",
            risk["risk_tier"],
            help="Predicted likelihood of customer cancellation based on tenure, monthly charges, contract type, and support add-ons.",
        )
        st.caption(
            "Illustrative logistic scorer calibrated to the verified IBM Telco EDA drivers "
            "(short tenure, high monthly charges, and month-to-month contracts)."
        )

    with c_right:
        st.subheader("Verified IBM Telco Churn Class Distribution (N = 7,032)")
        fig_c = go.Figure(
            go.Bar(
                x=["Retained (No)", "Churned (Yes)"],
                y=[TELCO_VERIFIED_SUMMARY["retained_count"], TELCO_VERIFIED_SUMMARY["churned_count"]],
                marker_color=[TEAL, RED],
                text=[
                    f"{TELCO_VERIFIED_SUMMARY['retained_count']:,} (73.6%)",
                    f"{TELCO_VERIFIED_SUMMARY['churned_count']:,} (26.4%)",
                ],
                textposition="outside",
            )
        )
        fig_c.update_layout(height=340, yaxis_title="Customers", plot_bgcolor="white")
        st.plotly_chart(fig_c, use_container_width=True)

        st.dataframe(pd.DataFrame(TELCO_VERIFIED_SUMMARY["key_drivers"]), use_container_width=True, hide_index=True)

# --- TAB 2: Retail Sales Forecasting ---
with tab2:
    st.subheader("Monthly Retail Sales — Stationarity & Multi-Month Forecast (from Lab5.R)")
    st.caption(
        "What this view shows: Projects 34 months of seasonal retail sales forward with a 95% prediction interval showing the realistic high/low forecast range."
    )
    horizon = st.slider("Forecast Horizon (Months)", 3, 24, 12)
    fc = forecast_retail_sales_seasonal(RETAIL_SALES_34M, horizon=horizon)
    fc_df = pd.DataFrame(fc["forecasts"])

    hist_x = list(range(1, len(RETAIL_SALES_34M) + 1))
    fut_x = list(range(len(RETAIL_SALES_34M) + 1, len(RETAIL_SALES_34M) + horizon + 1))

    fig_ts = go.Figure()
    fig_ts.add_trace(go.Scatter(x=hist_x, y=RETAIL_SALES_34M, mode="lines+markers", name="Actual Sales (₹ Lakhs)", line=dict(color=NAVY, width=2.5)))
    fig_ts.add_trace(go.Scatter(x=fut_x, y=fc_df["point_forecast"], mode="lines+markers", name="Point Forecast", line=dict(color=TEAL, width=2.5, dash="dash")))
    fig_ts.add_trace(
        go.Scatter(
            x=fut_x + fut_x[::-1],
            y=list(fc_df["hi_95"]) + list(fc_df["lo_95"])[::-1],
            fill="toself",
            fillcolor="rgba(13, 148, 136, 0.16)",
            line=dict(color="rgba(255,255,255,0)"),
            name="95% Prediction Interval",
        )
    )
    fig_ts.update_layout(height=390, xaxis_title="Month Index (Jan 2022 = 1)", yaxis_title="Sales (₹ Lakhs)", plot_bgcolor="white")
    st.plotly_chart(fig_ts, use_container_width=True)

    st.caption(
        "Note: In `r_scripts/02_arima_time_series_forecasting.R`, `tseries::adf.test()` confirms raw "
        "non-stationarity (p = 0.5306 > 0.05), followed by differencing, `forecast::auto.arima()`, and `checkresiduals()`."
    )

# --- TAB 3: ML Hygiene & Leakage Audit ---
with tab3:
    st.subheader("ML Code Quality & Target Leakage Fixes Applied Across the R Suite")
    st.caption(
        "What this view shows: Documents the 4 modeling and code-hygiene defects caught during refactoring—verified automatically by pytest."
    )
    audit_df = pd.DataFrame(R_AUDIT_FIXES)
    audit_df.columns = ["R Script", "Original Issue Found", "Engineering Fix Applied", "Severity"]
    st.dataframe(audit_df, use_container_width=True, hide_index=True)

    st.markdown(
        """
        **Why Target Leakage Matters (`04_svm_neuralnet_leakage_free.R`):**
        - In the raw lab draft (`LAB6.R`), the binary target `Result <- ifelse(math.score >= 40, 1, 0)` was created and then `math.score` was left inside the feature matrix for both `svm(Result ~ .)` and `neuralnet(...)`.
        - That produces deceptive ~100% accuracy because the model merely learns the threshold `math.score >= 40`.
        - Dropping `math.score` and fitting Min-Max normalization strictly on the training split ensures an honest generalization test predicting Math Pass/Fail from Reading, Writing, and demographic features.
        """
    )

# --- TAB 4: OLS vs GLS AR(1) Diagnostics ---
with tab4:
    st.subheader("Advertising Spend vs. Monthly Sales — OLS Fit & Autocorrelation Diagnostics")
    st.caption(
        "What this view shows: Predicts monthly sales from ad spend while checking the Residuals vs. Fitted plot and Durbin-Watson statistic for serial correlation."
    )
    ad_input = st.slider("Test Advertising Spend (₹ Lakhs)", 5.0, 50.0, 38.0, step=1.0)
    ols = compute_ols_regression(AD_SPEND_LAKHS, MONTHLY_SALES_LAKHS, predict_x=ad_input)

    o1, o2, o3, o4 = st.columns(4)
    o1.metric(
        "OLS Equation",
        f"y = {ols['intercept']:.2f} + {ols['slope']:.2f}x",
        help="Linear regression equation estimating Monthly Sales (y) from Advertising Spend (x).",
    )
    o2.metric(
        "R² / Pearson r",
        f"{ols['r_squared']:.4f}",
        f"r = {ols['pearson_r']:.4f}",
        help="Share of sales variance explained by ad spend (R²) and linear correlation strength (r).",
    )
    o3.metric(
        "Durbin-Watson Stat",
        f"{ols['durbin_watson']:.3f}",
        f"AR(1) ρ = {ols['ar1_rho']:.2f}",
        help="Tests whether regression errors correlate across time; ~2.0 is ideal, while values far below 2.0 signal positive autocorrelation.",
    )
    o4.metric(
        f"Predicted Sales @ ₹{ad_input:.0f}L",
        f"₹{ols['predicted_y']:.2f}L",
        help="Expected monthly sales predicted by the OLS model at your selected advertising budget.",
    )

    d_left, d_right = st.columns(2)
    with d_left:
        fig_ols = go.Figure()
        fig_ols.add_trace(go.Scatter(x=AD_SPEND_LAKHS, y=MONTHLY_SALES_LAKHS, mode="markers", name="Observed", marker=dict(size=10, color=NAVY)))
        fig_ols.add_trace(go.Scatter(x=AD_SPEND_LAKHS, y=ols["fitted"], mode="lines", name="OLS Fit", line=dict(color=TEAL, width=2.5)))
        fig_ols.add_trace(go.Scatter(x=[ad_input], y=[ols["predicted_y"]], mode="markers", name="Query Prediction", marker=dict(size=13, color=RED, symbol="star")))
        fig_ols.update_layout(title="OLS Regression Fit", xaxis_title="Ad Spend (₹ Lakhs)", yaxis_title="Monthly Sales (₹ Lakhs)", height=350, plot_bgcolor="white")
        st.plotly_chart(fig_ols, use_container_width=True)

    with d_right:
        fig_res = go.Figure()
        fig_res.add_trace(go.Scatter(x=ols["fitted"], y=ols["residuals"], mode="markers+lines", name="Residuals", marker=dict(size=9, color=NAVY)))
        fig_res.add_hline(y=0, line_dash="dash", line_color=RED)
        fig_res.update_layout(title="Residuals vs. Fitted (Autocorrelation Pattern)", xaxis_title="Fitted Sales (₹ Lakhs)", yaxis_title="Residual (₹ Lakhs)", height=350, plot_bgcolor="white")
        st.plotly_chart(fig_res, use_container_width=True)

    st.info(
        f"Because Durbin-Watson ({ols['durbin_watson']:.3f}) is well below 2.0 (positive serial correlation in residuals), "
        "`r_scripts/05_regression_diagnostics_gls.R` fits `nlme::gls(monthly_sales ~ advertising_spend, correlation = corAR1())` "
        "to obtain autocorrelation-consistent standard errors."
    )
