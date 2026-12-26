-- Validation after loading the CSV with notebooks/01_load_data.ipynb
USE hr_attrition;

-- 1. Row count and attrition headline (expect 1470 rows, 237 left, 16.12%)
SELECT
    COUNT(*)                                          AS employees,
    SUM(attrition = 'Yes')                            AS left_company,
    ROUND(100 * AVG(attrition = 'Yes'), 2)            AS attrition_pct
FROM employees;

-- 2. Missing values in the key columns (expect all zeros)
SELECT
    SUM(attrition IS NULL)      AS null_attrition,
    SUM(monthly_income IS NULL) AS null_income,
    SUM(job_role IS NULL)       AS null_job_role,
    SUM(over_time IS NULL)      AS null_over_time
FROM employees;

-- 3. Columns that never change (carry no information, dropped later in the model)
SELECT
    COUNT(DISTINCT employee_count) AS employee_count_values,
    COUNT(DISTINCT over18)         AS over18_values,
    COUNT(DISTINCT standard_hours) AS standard_hours_values
FROM employees;
