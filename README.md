# Employee Attrition Analytics and Prediction (IBM HR dataset)

One dataset, two outputs: a **data analytics** view of who leaves and why, and a **data science** model that flags employees at risk of leaving.

**Stack:** MySQL, SQL (CTEs, window functions), Python (pandas, scikit-learn, matplotlib, seaborn), Power BI (DAX), Excel-ready CSV exports.

## The business question

> Which employees leave, what do they have in common, and can we flag the ones at risk early enough for HR to act?

## Headline results

| | Result |
|---|---|
| Employees analysed | 1,470 (237 left, **16.12%** attrition) |
| Overtime vs no overtime | **30.5%** vs **10.4%** attrition |
| Monthly income under 3k vs 10k+ | **28.6%** vs **8.9%** |
| First 2 years at the company vs 10+ years | **29.8%** vs **8.1%** |
| Highest-risk segment (overtime, income under 5k, 0-3 years tenure) | **53.5%** attrition (54 of 101 employees) |
| Model | Logistic Regression, ROC-AUC **0.80** on held-out employees, recall **64%** |
| Risk bands | Actual attrition: Low **4.1%**, Medium **14.7%**, High **43.3%** |

## Dashboards

| Analytics dashboard | Prediction dashboard: high-risk watchlist |
|---|---|
| ![DA dashboard](docs/hr_da_dashboard.png) | ![Watchlist](docs/hr_ds_watchlist.png) |

Model performance charts (from `notebooks/03_attrition_model.ipynb`):

| ROC curves | What drives the prediction |
|---|---|
| ![ROC curves](docs/05_roc_curves.png) | ![Feature importance](docs/07_feature_importance.png) |

## Part 1: Data analytics

**Pipeline:** raw CSV loaded into a MySQL table (`sql/`, `notebooks/01_load_data.ipynb`), validated, analysed with SQL, explored in Python, then visualised in Power BI.

### What the data shows

**By role and department** (`sql/03_attrition_overview.sql`)
- Sales (20.6%) and Human Resources (19.1%) lose a larger share of staff than R&D (13.8%).
- **Sales Representatives leave at 39.8%**, the highest of any role. Laboratory Technicians (23.9%) and Human Resources roles (23.1%) follow.

**Drivers** (`sql/04_attrition_drivers.sql`)

| Factor | Higher-attrition group | Lower-attrition group |
|---|---|---|
| Overtime | Yes: 30.5% | No: 10.4% |
| Monthly income | Under 3k: 28.6% | 10k+: 8.9% |
| Tenure | 0-2 years: 29.8% | 10+ years: 8.1% |
| Business travel | Frequently: 24.9% | Non-travel: 8.0% |
| Marital status | Single: 25.5% | Divorced: 10.1% |
| Stock options | Level 0: 24.4% | Level 1: 9.4% |
| Job satisfaction | Lowest score: 22.8% | Highest score: 11.3% |

**Pay relative to role** (`sql/05_pay_vs_role.sql`): splitting each job role into pay quartiles, the lowest-paid quartile left at **19.5%**, against 13.6% in the third quartile.

**Combined risk** (`sql/06_high_risk_segments.sql`): overtime workers earning under 5k in their first 3 years left at **53.5%**, while employees with no overtime, income of 5k or more and 4+ years of tenure left at 7.1%.

### Python EDA (`notebooks/02_eda.ipynb`)
- No missing values and no duplicate rows. Three columns hold a single value only (`EmployeeCount`, `Over18`, `StandardHours`) and were dropped for modelling.
- Median monthly income: **5,204** for employees who stayed vs **3,202** for those who left.
- IQR outlier check on income: 114 employees (7.8%) above the 16,581 upper fence, all high earners.
- Experience, job level, tenure in role, income and age are all negatively correlated with leaving.

## Part 2: Data science

**Goal:** rank employees by their likelihood of leaving, so HR can prioritise conversations.

**Method** (`notebooks/03_attrition_model.ipynb`)
- 30 input features (23 numeric, 7 categorical). Numeric columns scaled, categorical columns one-hot encoded, inside a scikit-learn pipeline.
- 80/20 stratified split: 1,176 employees for training and 294 held out (47 leavers).
- Only 16% of employees left, so a model that always predicts "stays" is 84% accurate and useless. I used **ROC-AUC, recall and precision** instead of accuracy, and balanced class weights.
- Models compared with 5-fold cross-validation on the training data, then tested once on the held-out employees.

| Model | CV ROC-AUC | Test ROC-AUC | Test recall | Test precision |
|---|---|---|---|---|
| Baseline (always "stays") | 0.500 | 0.500 | 0.000 | 0.000 |
| **Logistic Regression** | **0.827** | **0.803** | **0.638** | 0.349 |
| Random Forest | 0.803 | 0.787 | 0.404 | 0.514 |

The small gap between cross-validated and test ROC-AUC suggests little overfitting.

**Threshold trade-off.** The cut-off decides how many leavers are caught against how many false alarms HR has to handle:

| Threshold | Employees flagged (of 294) | Leavers caught (recall) | Flagged who really leave (precision) |
|---|---|---|---|
| 0.3 | 134 | 80.9% | 28.4% |
| 0.5 | 86 | 63.8% | 34.9% |
| 0.7 | 41 | 44.7% | 51.2% |

**What drives the prediction** (permutation importance on held-out data): **overtime** is by far the strongest driver, followed by the number of companies worked for, marital status, years since last promotion, job satisfaction and business travel. This agrees with the SQL and EDA findings.

**Does the score rank people usefully?** Risk scores were produced out-of-fold, so nobody is scored by a model that saw them. Real attrition rose steeply across bands:

| Risk band | Employees | Actually left | Attrition |
|---|---|---|---|
| Low | 752 | 31 | 4.1% |
| Medium | 367 | 54 | 14.7% |
| High | 351 | 152 | 43.3% |

## Recommendations

These are associations in the data, not proven causes.

1. **Review overtime**, starting with Sales roles. Overtime is the strongest signal in both the analysis and the model.
2. **Focus early-tenure support** on employees in their first 2 years who earn under 3k, the group with the highest combined risk.
3. **Check pay against role**, since the lowest-paid quartile within each role leaves most often.
4. **Use the risk list as a prompt for conversations**, not as an automatic decision about any person. About 1 in 3 flagged employees really leaves.

## Limitations

- The IBM HR Analytics dataset is a **fictional dataset** created by IBM data scientists, so results show method rather than a real company.
- One snapshot of 1,470 employees: no dates, so no trends over time.
- The held-out set has only 47 leavers, so metrics carry noticeable uncertainty.
- ROC-AUC of 0.80 is useful for ranking but not precise. The model misses about a third of leavers at the default threshold.
- Attrition drivers shown here are correlations.

## Repository structure

```
sql/          00-06: database, table, validation and analysis queries
notebooks/    01 load data, 02 EDA, 03 attrition model
dashboard/    hr_da_dashboard.pbix, hr_ds_dashboard.pbix
docs/         charts and dashboard screenshots
data/         raw CSV (not included, see below)
```

## How to reproduce

1. Download the **IBM HR Analytics Employee Attrition & Performance** dataset from Kaggle and place `WA_Fn-UseC_-HR-Employee-Attrition.csv` in `data/`.
2. In MySQL, run `sql/00_create_database.sql` and `sql/01_create_table.sql`.
3. Run `notebooks/01_load_data.ipynb` to load the CSV.
4. Run `sql/02_validation_checks.sql` to `sql/06_high_risk_segments.sql`.
5. Run `notebooks/02_eda.ipynb`, then `notebooks/03_attrition_model.ipynb`, which exports the CSVs used by the prediction dashboard.

## Author

Hemavarshini G B | [GitHub](https://github.com/Hemavarshini-25) | [LinkedIn](https://linkedin.com/in/hemavarshini2102)
