
USE hr_attrition;

-- 1. Pay position vs the average income of the same job role
WITH role_avg AS (
    SELECT job_role, AVG(monthly_income) AS avg_income
    FROM employees
    GROUP BY job_role
)
SELECT
    CASE WHEN e.monthly_income < r.avg_income
         THEN 'Below role average' ELSE 'At or above role average' END AS pay_position,
    COUNT(*)                                AS employees,
    SUM(e.attrition = 'Yes')                AS left_company,
    ROUND(100 * AVG(e.attrition = 'Yes'), 2) AS attrition_pct
FROM employees e
JOIN role_avg r ON r.job_role = e.job_role
GROUP BY pay_position;

-- 2. Income quartile inside each job role (1 = lowest paid in the role)
WITH ranked AS (
    SELECT *,
           NTILE(4) OVER (PARTITION BY job_role ORDER BY monthly_income) AS income_quartile
    FROM employees
)
SELECT
    income_quartile,
    COUNT(*)                                AS employees,
    SUM(attrition = 'Yes')                  AS left_company,
    ROUND(100 * AVG(attrition = 'Yes'), 2)  AS attrition_pct
FROM ranked
GROUP BY income_quartile
ORDER BY income_quartile;
