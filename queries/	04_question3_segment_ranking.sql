-- Compare the Stack Overflow median salary with the Eurostat salary, by country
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
