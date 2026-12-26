
USE hr_attrition;

WITH banded AS (
    SELECT
        over_time,
        CASE WHEN monthly_income < 5000 THEN 'Income under 5k' ELSE 'Income 5k+' END AS income_band,
        CASE WHEN years_at_company <= 3 THEN 'Tenure 0-3 yrs'  ELSE 'Tenure 4+ yrs' END AS tenure_band,
        attrition
    FROM employees
),
segments AS (
    SELECT
        over_time, income_band, tenure_band,
        COUNT(*)                                AS employees,
        SUM(attrition = 'Yes')                  AS left_company,
        ROUND(100 * AVG(attrition = 'Yes'), 2)  AS attrition_pct
    FROM banded
    GROUP BY over_time, income_band, tenure_band
    HAVING COUNT(*) >= 30
)
SELECT
    RANK() OVER (ORDER BY attrition_pct DESC) AS risk_rank,
    over_time, income_band, tenure_band, employees, left_company, attrition_pct
FROM segments
ORDER BY risk_rank;
