Add-Type -AssemblyName System.Drawing

$outDir = "C:\Users\harsh\Documents\TP\Mit\portfolio_staging\08-r-predictive-analytics-forecasting-suite\assets\charts"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function New-Canvas {
    param([int]$W = 1280, [int]$H = 720)
    $bmp = New-Object System.Drawing.Bitmap($W, $H)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $g.Clear([System.Drawing.Color]::White)
    return @{ Bmp = $bmp; G = $g; W = $W; H = $H }
}

$fontTitle    = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold)
$fontSubtitle = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
$fontAxis     = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$fontLabel    = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Regular)
$fontVal      = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$fontFoot     = New-Object System.Drawing.Font("Segoe UI", 8.5, [System.Drawing.FontStyle]::Italic)

$brushNavy  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(29, 78, 216))
$brushTeal  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(13, 148, 136))
$brushRed   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(220, 38, 38))
$brushAmber = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(217, 119, 6))
$brushDark  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(15, 23, 42))
$brushMuted = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(71, 85, 105))
$brushBand  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(45, 13, 148, 136))
$brushCard  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(248, 250, 252))

$penGrid     = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(226, 232, 240), 1)
$penAxis     = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(100, 116, 139), 1.5)
$penNavy     = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(29, 78, 216), 3.0)
$penTealDash = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(13, 148, 136), 3.0)
$penTealDash.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$penRedDash  = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 38, 38), 2.0)
$penRedDash.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash

$sfCenter = New-Object System.Drawing.StringFormat; $sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfRight  = New-Object System.Drawing.StringFormat; $sfRight.Alignment  = [System.Drawing.StringAlignment]::Far

# ==============================================================================
# CHART 1: Telco Churn Class Split & Verified Model Drivers
# ==============================================================================
$c = New-Canvas; $g = $c.G
$g.DrawString("Telco Customer Churn: Verified Class Imbalance & Risk Profile", $fontTitle, $brushDark, 60, 28)
$g.DrawString("IBM Telco Dataset (N = 7,032 cleaned after dropping 11 blank TotalCharges rows) | 70/30 Stratified Split", $fontSubtitle, $brushMuted, 60, 64)

$left = 100; $top = 140; $right = 640; $bottom = 590; $plotW = $right - $left; $plotH = $bottom - $top
$maxY = 6000.0
for ($v = 0; $v -le 6000; $v += 1500) {
    $y = $bottom - ($v / $maxY) * $plotH
    $g.DrawLine($penGrid, $left, $y, $right, $y)
    $g.DrawString($v.ToString("N0"), $fontLabel, $brushMuted, $left - 10, $y - 8, $sfRight)
}
$g.DrawLine($penAxis, $left, $bottom, $right, $bottom)
$g.DrawLine($penAxis, $left, $top, $left, $bottom)

$h1 = (5174.0 / $maxY) * $plotH
$h2 = (1858.0 / $maxY) * $plotH
$g.FillRectangle($brushTeal, [float]195, [float]($bottom - $h1), [float]130, [float]$h1)
$g.FillRectangle($brushRed,  [float]415, [float]($bottom - $h2), [float]130, [float]$h2)
$g.DrawString("5,174 (73.6%)", $fontVal, $brushTeal, 260, [float]($bottom - $h1 - 24), $sfCenter)
$g.DrawString("1,858 (26.4%)", $fontVal, $brushRed,  480, [float]($bottom - $h2 - 24), $sfCenter)
$g.DrawString("Retained (No)", $fontAxis, $brushDark, 260, $bottom + 14, $sfCenter)
$g.DrawString("Churned (Yes)", $fontAxis, $brushDark, 480, $bottom + 14, $sfCenter)

# Right panel: Retention Drivers & Modeling Hygiene
$g.FillRectangle($brushCard, 700, 140, 520, 450)
$g.DrawRectangle($penGrid, 700, 140, 520, 450)
$g.DrawString("Key Churn Drivers & Pipeline Hygiene", $fontAxis, $brushNavy, 725, 165)

$bullets = @(
    @("1. Month-to-Month Contracts", "Highest churn propensity vs. 1-yr / 2-yr plans"),
    @("2. Early-Stage Tenure (< 12 mo)", "Steepest attrition during first billing year"),
    @("3. High Monthly Charges", "Price-sensitive cohorts churn without bundled value"),
    @("4. Modeling Fix (customerID)", "Dropped unique ID before glm() & randomForest()"),
    @("5. Evaluation Upgrade", "Added ROC/AUC, Precision, Recall & F1 via pROC")
)
$by = 215
foreach ($b in $bullets) {
    $g.DrawString($b[0], $fontVal, $brushDark, 725, $by)
    $g.DrawString($b[1], $fontLabel, $brushMuted, 745, $by + 22)
    $by += 70
}
$g.DrawString("Source: r_scripts/01_telco_churn_classification.R (IBM Telco Customer Churn, Kaggle).", $fontFoot, $brushMuted, 60, 680)
$c.Bmp.Save((Join-Path $outDir "01_telco_churn_drivers.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.Bmp.Dispose()

# ==============================================================================
# CHART 2: Retail Sales 34-Month History + 12-Month Forecast with 95% PI
# ==============================================================================
$c = New-Canvas; $g = $c.G
$g.DrawString("Monthly Retail Sales: 34-Month History & 12-Month Forecast", $fontTitle, $brushDark, 60, 28)
$g.DrawString("Non-stationary series (ADF p = 0.5306 > 0.05) -> Differenced ARIMA / Holt Trend Forecast (INR Lakhs)", $fontSubtitle, $brushMuted, 60, 64)

$left = 100; $top = 130; $right = 1210; $bottom = 605; $plotW = $right - $left; $plotH = $bottom - $top
$hist = @(120,135,150,160,170,190,210,220,200,230,260,300,210,225,265,285,305,315,295,330,360,420,240,260,275,290,305,325,345,355,335,370,410,480)

# Compute Holt trend forecast matching src/predictive_suite.py (alpha=0.45, beta=0.20)
$lvl = [double]$hist[0]; $trd = [double]($hist[1] - $hist[0]); $sse = 0.0
for ($i = 1; $i -lt $hist.Count; $i++) {
    $pred = $lvl + $trd
    $err = $hist[$i] - $pred
    $sse += $err * $err
    $prev = $lvl
    $lvl = 0.45 * $hist[$i] + 0.55 * $pred
    $trd = 0.20 * ($lvl - $prev) + 0.80 * $trd
}
$sigma = [math]::Sqrt($sse / ($hist.Count - 2))
$fcPt = @(); $fcHi = @(); $fcLo = @()
for ($h = 1; $h -le 12; $h++) {
    $pt = $lvl + $h * $trd
    $se = $sigma * [math]::Sqrt($h)
    $fcPt += $pt; $fcHi += ($pt + 1.96 * $se); $fcLo += ($pt - 1.96 * $se)
}

$maxY = 1000.0
for ($v = 0; $v -le 1000; $v += 200) {
    $y = $bottom - ($v / $maxY) * $plotH
    $g.DrawLine($penGrid, $left, $y, $right, $y)
    $g.DrawString("Rs $v", $fontLabel, $brushMuted, $left - 10, $y - 8, $sfRight)
}
$g.DrawLine($penAxis, $left, $bottom, $right, $bottom)
$g.DrawLine($penAxis, $left, $top, $left, $bottom)

function Map-M($m) { return [float]($left + (($m - 1) / 45.0) * $plotW) }
function Map-S($s) { return [float]($bottom - ($s / $maxY) * $plotH) }

# 95% confidence polygon
[System.Drawing.PointF[]]$poly = @()
for ($h = 1; $h -le 12; $h++) { $poly += New-Object System.Drawing.PointF((Map-M (34 + $h)), (Map-S ([math]::Min($maxY, $fcHi[$h-1])))) }
for ($h = 12; $h -ge 1; $h--) { $poly += New-Object System.Drawing.PointF((Map-M (34 + $h)), (Map-S ([math]::Max(0, $fcLo[$h-1])))) }
$g.FillPolygon($brushBand, $poly)

[System.Drawing.PointF[]]$hPts = @()
for ($i = 0; $i -lt $hist.Count; $i++) { $hPts += New-Object System.Drawing.PointF((Map-M ($i + 1)), (Map-S $hist[$i])) }
$g.DrawLines($penNavy, $hPts)

[System.Drawing.PointF[]]$fPts = @(New-Object System.Drawing.PointF((Map-M 34), (Map-S $hist[33])))
for ($h = 1; $h -le 12; $h++) { $fPts += New-Object System.Drawing.PointF((Map-M (34 + $h)), (Map-S $fcPt[$h-1])) }
$g.DrawLines($penTealDash, $fPts)

foreach ($m in @(1, 12, 24, 34, 40, 46)) {
    $g.DrawString("M$m", $fontAxis, $brushDark, (Map-M $m), $bottom + 12, $sfCenter)
}
$g.DrawLine($penNavy, 740, 102, 775, 102); $g.DrawString("Actual (34 Mo)", $fontAxis, $brushDark, 782, 93)
$g.DrawLine($penTealDash, 920, 102, 955, 102); $g.DrawString("12-Mo Forecast", $fontAxis, $brushDark, 962, 93)
$g.FillRectangle($brushBand, 1095, 95, 22, 14); $g.DrawString("95% PI", $fontAxis, $brushDark, 1122, 93)
$g.DrawString("Source: r_scripts/02_arima_time_series_forecasting.R & src/predictive_suite.py (INR Lakhs).", $fontFoot, $brushMuted, 60, 680)
$c.Bmp.Save((Join-Path $outDir "02_retail_sales_arima_forecast.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.Bmp.Dispose()

# ==============================================================================
# CHART 3: ML Hygiene & R Bug-Fix Scorecard
# ==============================================================================
$c = New-Canvas; $g = $c.G
$g.DrawString("ML Engineering & Code Hygiene Audit Across R Scripts", $fontTitle, $brushDark, 60, 28)
$g.DrawString("4 verified defects resolved before GitHub publication (Target Leakage, ID Leakage, Runtime Order, Path Hygiene)", $fontSubtitle, $brushMuted, 60, 64)

$cards = @(
    @("CRITICAL FIX 1: Target Leakage (LAB6.R -> 04_svm_neuralnet_leakage_free.R)",
      "Before: Result = ifelse(math.score >= 40, 1, 0), yet math.score remained inside svm() & neuralnet() -> fake ~100% accuracy.",
      "After: Dropped math.score before training; Min-Max scaling fit strictly on train split; honest ROC/AUC evaluation.", $brushRed),
    @("CRITICAL FIX 2: ID Memorization (PAF_CCA2 -> 01_telco_churn_classification.R)",
      "Before: glm(Churn ~ ., data = train_data) retained unique customerID column, causing rank-deficient dummy expansion.",
      "After: Dropped customerID prior to 70/30 stratified split; added Precision, Recall, F1 & pROC AUC alongside Accuracy.", $brushRed),
    @("HIGH FIX 3: Runtime Order & Typo (Lab3 -> 03_heart_disease_decision_tree_rf.R)",
      "Before: confusionMatrix(rf_pred, ...) executed before rf_pred <- predict(...), plus typo install.ackages('rpart.plot').",
      "After: Corrected execution order, fixed typo, and added built-in R airquality fallback when Kaggle CSV is absent.", $brushAmber),
    @("HYGIENE FIX 4: Reproducibility & PII Removal (All 5 R Scripts)",
      "Before: Hardcoded C:/Users/... paths, interactive View()/install.packages(), 20-row toy fraud script (Lab7 dot typo), PRNs.",
      "After: Clean relative data/ paths, excluded toy scripts & raw Kaggle CSVs, stripped PII, added automated pytest guards.", $brushTeal)
)

$cy = 125
foreach ($card in $cards) {
    $g.FillRectangle($brushCard, 60, $cy, 1160, 118)
    $g.FillRectangle($card[3], 60, $cy, 10, 118)
    $g.DrawRectangle($penGrid, 60, $cy, 1160, 118)
    $g.DrawString($card[0], $fontVal, $brushDark, 86, $cy + 14)
    $g.DrawString($card[1], $fontLabel, $brushMuted, 86, $cy + 46)
    $g.DrawString($card[2], $fontLabel, $brushNavy, 86, $cy + 76)
    $cy += 136
}
$g.DrawString("Verified automatically by tests/test_predictive_suite.py across all 5 R scripts.", $fontFoot, $brushMuted, 60, 680)
$c.Bmp.Save((Join-Path $outDir "03_ml_bug_and_leakage_audit.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.Bmp.Dispose()

# ==============================================================================
# CHART 4: OLS Fit & Residuals vs. Fitted (Sales_data.R)
# ==============================================================================
$c = New-Canvas; $g = $c.G
$g.DrawString("Regression Diagnostics: OLS Fit & Serial Residual Pattern", $fontTitle, $brushDark, 60, 28)
$g.DrawString("Ad Spend vs. Monthly Sales: r = 0.9986, R^2 = 0.9972 | Durbin-Watson = 0.95 (< 2.0) -> Motivates GLS AR(1)", $fontSubtitle, $brushMuted, 60, 64)

$ad = @(5,8,10,12,15,18,20,22,25,30)
$sl = @(52,60,65,72,80,90,96,105,115,130)
# Exact OLS: intercept = 34.0686, slope = 3.1777
$int = 34.0686; $slp = 3.1777

# Left Panel: Scatter + OLS line
$l1 = 95; $t1 = 140; $r1 = 605; $b1 = 595; $w1 = $r1 - $l1; $h1 = $b1 - $t1
for ($v = 40; $v -le 140; $v += 20) {
    $y = $b1 - (($v - 40.0) / 100.0) * $h1
    $g.DrawLine($penGrid, $l1, $y, $r1, $y)
    $g.DrawString("$v", $fontLabel, $brushMuted, $l1 - 8, $y - 8, $sfRight)
}
$g.DrawLine($penAxis, $l1, $b1, $r1, $b1); $g.DrawLine($penAxis, $l1, $t1, $l1, $b1)
$xStart = [float]($l1 + ((5.0 - 0.0) / 35.0) * $w1); $yStart = [float]($b1 - (($int + $slp * 5.0 - 40.0) / 100.0) * $h1)
$xEnd   = [float]($l1 + ((30.0 - 0.0) / 35.0) * $w1); $yEnd  = [float]($b1 - (($int + $slp * 30.0 - 40.0) / 100.0) * $h1)
$g.DrawLine($penTealDash, $xStart, $yStart, $xEnd, $yEnd)
for ($i = 0; $i -lt $ad.Count; $i++) {
    $px = [float]($l1 + ($ad[$i] / 35.0) * $w1)
    $py = [float]($b1 - (($sl[$i] - 40.0) / 100.0) * $h1)
    $g.FillEllipse($brushNavy, $px - 6, $py - 6, 12, 12)
}
$g.DrawString("OLS Regression Fit (Ad Spend vs. Sales)", $fontAxis, $brushDark, [float](($l1+$r1)/2), $t1 - 24, $sfCenter)
$g.DrawString("Advertising Spend (INR Lakhs)", $fontAxis, $brushDark, [float](($l1+$r1)/2), $b1 + 22, $sfCenter)

# Right Panel: Residuals vs. Fitted
$l2 = 700; $t2 = 140; $r2 = 1210; $b2 = 595; $w2 = $r2 - $l2; $h2 = $b2 - $t2
for ($v = -3; $v -le 3; $v += 1) {
    $y = $b2 - (($v + 3.0) / 6.0) * $h2
    $g.DrawLine($penGrid, $l2, $y, $r2, $y)
    $g.DrawString("$v", $fontLabel, $brushMuted, $l2 - 8, $y - 8, $sfRight)
}
$g.DrawLine($penAxis, $l2, $b2, $r2, $b2); $g.DrawLine($penAxis, $l2, $t2, $l2, $b2)
$yZero = [float]($b2 - (3.0 / 6.0) * $h2)
$g.DrawLine($penRedDash, $l2, $yZero, $r2, $yZero)

[System.Drawing.PointF[]]$resPts = @()
for ($i = 0; $i -lt $ad.Count; $i++) {
    $fit = $int + $slp * $ad[$i]
    $res = $sl[$i] - $fit
    $px = [float]($l2 + (($fit - 45.0) / 90.0) * $w2)
    $py = [float]($b2 - (($res + 3.0) / 6.0) * $h2)
    $resPts += New-Object System.Drawing.PointF($px, $py)
    $g.FillEllipse($brushNavy, $px - 6, $py - 6, 12, 12)
}
$g.DrawLines($penNavy, $resPts)
$g.DrawString("Residuals vs. Fitted (U-Shaped Serial Pattern)", $fontAxis, $brushDark, [float](($l2+$r2)/2), $t2 - 24, $sfCenter)
$g.DrawString("Fitted Monthly Sales (INR Lakhs)", $fontAxis, $brushDark, [float](($l2+$r2)/2), $b2 + 22, $sfCenter)
$g.DrawString("Source: r_scripts/05_regression_diagnostics_gls.R (lmtest::dwtest & nlme::gls AR(1)).", $fontFoot, $brushMuted, 60, 680)
$c.Bmp.Save((Join-Path $outDir "04_ols_regression_diagnostics.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.Bmp.Dispose()

Write-Output "Generated 4 charts successfully in $outDir"
