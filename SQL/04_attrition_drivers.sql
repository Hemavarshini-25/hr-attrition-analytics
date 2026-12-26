
USE hr_attrition;

SELECT driver, value, employees, left_company, attrition_pct
FROM (
    SELECT 'OverTime' AS driver, over_time AS value,
           COUNT(*) AS employees, SUM(attrition = 'Yes') AS left_company,
           ROUND(100 * AVG(attrition = 'Yes'), 2) AS attrition_pct
    FROM employees GROUP BY over_time

    UNION ALL
    SELECT 'BusinessTravel', business_travel,
           COUNT(*), SUM(attrition = 'Yes'), ROUND(100 * AVG(attrition = 'Yes'), 2)
    FROM employees GROUP BY business_travel

    UNION ALL
    SELECT 'MaritalStatus', marital_status,
           COUNT(*), SUM(attrition = 'Yes'), ROUND(100 * AVG(attrition = 'Yes'), 2)
    FROM employees GROUP BY marital_status

    UNION ALL
    SELECT 'StockOptionLevel', CAST(stock_option_level AS CHAR),
           COUNT(*), SUM(attrition = 'Yes'), ROUND(100 * AVG(attrition = 'Yes'), 2)
    FROM employees GROUP BY stock_option_level

    UNION ALL
    SELECT 'JobSatisfaction (1 low - 4 high)', CAST(job_satisfaction AS CHAR),
           COUNT(*), SUM(attrition = 'Yes'), ROUND(100 * AVG(attrition = 'Yes'), 2)
    FROM employees GROUP BY job_satisfaction

    UNION ALL
    SELECT 'IncomeBand (monthly)',
           CASE WHEN monthly_income < 3000  THEN '1. Under 3k'
                WHEN monthly_income < 6000  THEN '2. 3k - 6k'
                WHEN monthly_income < 10000 THEN '3. 6k - 10k'
                ELSE '4. 10k+' END AS band,
           COUNT(*), SUM(attrition = 'Yes'), ROUND(100 * AVG(attrition = 'Yes'), 2)
    FROM employees GROUP BY band

    UNION ALL
    SELECT 'TenureBand (years at company)',
           CASE WHEN years_at_company <= 2  THEN '1. 0-2 years'
                WHEN years_at_company <= 5  THEN '2. 3-5 years'
                WHEN years_at_company <= 10 THEN '3. 6-10 years'
                ELSE '4. 10+ years' END AS band,
           COUNT(*), SUM(attrition = 'Yes'), ROUND(100 * AVG(attrition = 'Yes'), 2)
    FROM employees GROUP BY band
) drivers
ORDER BY driver, value;
