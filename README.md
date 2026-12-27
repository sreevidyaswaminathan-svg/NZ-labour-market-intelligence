**New Zealand Labour Market Intelligence**
An end-to-end economic and statistical analytics project using official Stats NZ Household Labour Force Survey (HLFS) data.
Technologies: R | PostgreSQL | SQL | Power BI | DAX | Time-Series Forecasting

**Project Objectives**
Analyse New Zealand's employment, unemployment, participation and underutilisation trends.
Compare labour market outcomes by sex.
Evaluate quarterly and annual changes.
Identify underlying trends using four-quarter moving averages.
Forecast unemployment rates for the next four quarters.

**Data and Methodology**
Source dataset: 1,291,373 observations across 58 columns.
Cleaned analytical dataset: 2,256 observations across 48 statistical series.
Historical coverage: March 2015 to September 2026.
Data validation included missing values, duplicate records, metadata, observation status and measurement units.

**Technical Implementation**
Stage	-Technology-	Implementation
Data preparation-	R	-Extraction, cleaning, transformation and validation
Statistical analysis-	R	-Historical trends, gender comparisons and forecasting
Database management-	PostgreSQL	-Relational schema, primary keys and data import
Advanced analytics-	SQL	-CTEs, ranking, window functions and rolling averages
Reporting layer-	SQL-	Six reusable analytical views
Business intelligence	-Power BI-	Data modelling, DAX measures and interactive visualisations

**Key Findings**
September 2026 seasonally adjusted indicators:
Indicator Rate
Unemployment-5.7%
Employment -66.4%
Labour force participation-70.4%
Underutilisation-13.8%

The analysis indicates softer labour market conditions, with unemployment and underutilisation increasing compared with the previous year.
Gender gaps narrowed across all four indicators between March 2015 and September 2026, although employment and participation gaps remained substantial.

**Forecasting**
ARIMA and naïve forecasting methods were evaluated using a historical holdout test. Both achieved the same test accuracy, and the simpler naïve model was selected.
Test MAE: 0.4625 percentage points
Test RMSE: 0.5012 percentage points
Forecast horizon: Four quarters
Point forecast: 5.7%
Prediction intervals were included to communicate forecast uncertainty.

**Power BI Dashboard**

****National Labour Market Overview ****
<img width="1162" height="677" alt="Overview" src="https://github.com/user-attachments/assets/ff1eab18-2609-417b-829f-a775f2b5cac1" />
**Gender Gap Analysis**
<img width="1147" height="657" alt="Gender Gap Analysis" src="https://github.com/user-attachments/assets/9b35b686-2ef5-43c9-a2cc-fb7f698e2adc" />
**Moving Average Analysis**
<img width="1086" height="577" alt="Moving Average analysis" src="https://github.com/user-attachments/assets/2e0c9f6e-2712-44fc-8929-fd8ef3feeddf" />
**Unemployment Forecast**
<img width="1117" height="482" alt="Forecast" src="https://github.com/user-attachments/assets/e85c6bf8-5c40-4992-89e5-85b216f1287f" />


**Limitations**

This is an independent portfolio project using published aggregate statistics. Findings are descriptive, and forecasts are model-based estimates rather than official Stats NZ predictions.
The Power BI file uses a local PostgreSQL connection and may require connection settings to be updated before refreshing.

**Data Source and Attribution**

**Stats NZ — Labour market statistics: September 2026 quarter
Source data: Stats NZ, licensed under CC BY 4.0.**

**Author
Sreevidya Swaminathan**
