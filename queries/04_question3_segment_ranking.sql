-- Query A: Stack Overflow median salary vs. Eurostat salary, by country (all analysts)
SELECT country,
       COUNT(*) AS responses,
       -- Stack Overflow median, converted from USD to EUR (ECB 2022 average rate)
       ROUND(MEDIAN(salary_usd / 1.0530), 0) AS so_median_eur,
       -- Eurostat salary, already in EUR
       salary_eur AS eurostat_eur,
       -- Gap as % of the Eurostat salary (negative = Stack Overflow is lower)
       ROUND((MEDIAN(salary_usd / 1.0530) - salary_eur) / salary_eur * 100, 1) AS gap_pct
FROM so_analysts
-- Join the two sources by country; only countries in both tables remain
INNER JOIN earnings USING (country)
GROUP BY country, salary_eur
-- Keep only countries with at least 10 responses
HAVING COUNT(*) >= 10
ORDER BY so_median_eur DESC;

-- Query B: Does the ranking change for data professionals?
-- Step 1: Median salary per country, all analysts
WITH total AS (
    SELECT country,
           COUNT(*) AS responses_all,
           ROUND(MEDIAN(salary_usd / 1.0530), 0) AS median_all
    FROM so_analysts
    GROUP BY country
    HAVING COUNT(*) >= 10
),
-- Step 2: Same calculation, only for analysts who are also data scientists or data engineers
segment AS (
    SELECT country,
           COUNT(*) AS responses_seg,
           ROUND(MEDIAN(salary_usd / 1.0530), 0) AS median_seg
    FROM so_analysts
    WHERE dev_type LIKE '%Data scientist%' OR dev_type LIKE '%Engineer, data%'
    GROUP BY country
    HAVING COUNT(*) >= 10
)
-- Step 3: Join both by country and rank each group by median salary
SELECT country,
       responses_all,
       median_all,
       responses_seg,
       median_seg,
       RANK() OVER (ORDER BY median_all DESC) AS rank_all,
       RANK() OVER (ORDER BY median_seg DESC) AS rank_seg
FROM total
INNER JOIN segment USING (country)
ORDER BY rank_seg;
