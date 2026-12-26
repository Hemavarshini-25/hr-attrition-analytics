USE hr_attrition;

-- 1. Company-wide attrition
SELECT
    COUNT(*)                               AS employees,
    SUM(attrition = 'Yes')                 AS left_company,
    ROUND(100 * AVG(attrition = 'Yes'), 2) AS attrition_pct
FROM employees;

-- 2. By department
SELECT
    department,
    COUNT(*)                               AS employees,
    SUM(attrition = 'Yes')                 AS left_company,
    ROUND(100 * AVG(attrition = 'Yes'), 2) AS attrition_pct
FROM employees
GROUP BY department
ORDER BY attrition_pct DESC;

-- 3. By job role: rank by attrition rate and show each role's share of all leavers
WITH role_stats AS (
    SELECT
        job_role,
        COUNT(*)                               AS employees,
        SUM(attrition = 'Yes')                 AS left_company,
        ROUND(100 * AVG(attrition = 'Yes'), 2) AS attrition_pct
    FROM employees
    GROUP BY job_role
)
SELECT
    RANK() OVER (ORDER BY attrition_pct DESC)                    AS risk_rank,
    job_role,
    employees,
    left_company,
    attrition_pct,
    ROUND(100.0 * left_company / SUM(left_company) OVER (), 1)   AS share_of_all_leavers
FROM role_stats
ORDER BY risk_rank;

-- 4. Subquery: roles whose attrition rate is above the company average
SELECT job_role,
       ROUND(100 * AVG(attrition = 'Yes'), 2) AS attrition_pct
FROM employees
GROUP BY job_role
HAVING AVG(attrition = 'Yes') > (SELECT AVG(attrition = 'Yes') FROM employees)
ORDER BY attrition_pct DESC;
