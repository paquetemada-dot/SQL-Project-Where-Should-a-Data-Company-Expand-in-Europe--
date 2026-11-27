-- Step 1: Reuse the Question 1 query as a CTE, so the three tests are calculated only once
WITH tests AS (
    SELECT country,
           -- Values behind each test, so the result is not lost
           ict_specialists_pct,
           ROUND(graduates_ict / graduates_total * 100, 2) AS ict_grad_pct,
           salary_eur,
           -- Limits for each test, as columns
           (SELECT value FROM eu_reference WHERE metric = 'ict_specialists_pct') AS talent_limit,
           (SELECT value FROM eu_reference WHERE metric = 'graduates_ict')
               / (SELECT value FROM eu_reference WHERE metric = 'graduates_total') * 100 AS pipeline_limit,
           (SELECT MEDIAN(salary_eur) FROM earnings) * 1.1 AS cost_limit,
           -- Test 1 (Talent): ICT specialists share vs. EU-27 benchmark from eu_reference
           CASE WHEN ict_specialists_pct >=
                (SELECT value FROM eu_reference WHERE metric = 'ict_specialists_pct')
                THEN 'Continues' ELSE 'Does not continue'
           END AS ict_specialist_pct_continue,
           -- Test 2 (Pipeline): ICT graduates share vs. EU-27 share (graduates_ict / graduates_total)
           CASE WHEN graduates_ict / graduates_total * 100 >=
                (SELECT value FROM eu_reference WHERE metric = 'graduates_ict')
                / (SELECT value FROM eu_reference WHERE metric = 'graduates_total') * 100
                THEN 'Continues' ELSE 'Does not continue'
           END AS graduates_ict_continue,
           -- Test 3 (Cost): Salary at most 10% above the median of all countries
           CASE WHEN salary_eur <= (SELECT MEDIAN(salary_eur) FROM earnings) * 1.1
                THEN 'Continues' ELSE 'Does not continue'
           END AS salary_eur_continue
    -- Start from ICT specialists and join the other two tables by country
    FROM ict_specialists
    INNER JOIN graduates USING (country)
    INNER JOIN earnings USING (country)
),
-- Step 2: Count the tests passed and calculate the gap to each limit, as % of the limit
-- (positive = passes with room, negative = fails)
distances AS (
    SELECT country,
           (CASE WHEN ict_specialist_pct_continue = 'Continues' THEN 1 ELSE 0 END)
         + (CASE WHEN graduates_ict_continue = 'Continues' THEN 1 ELSE 0 END)
         + (CASE WHEN salary_eur_continue = 'Continues' THEN 1 ELSE 0 END) AS tests_passed,
           ROUND((ict_specialists_pct - talent_limit) / talent_limit * 100, 1) AS talent_gap_pct,
           ROUND((ict_grad_pct - pipeline_limit) / pipeline_limit * 100, 1) AS pipeline_gap_pct,
           -- For cost, being below the limit is good, so the subtraction is reversed
           ROUND((cost_limit - salary_eur) / cost_limit * 100, 1) AS cost_gap_apct
    FROM tests
)
-- Step 3: Rank by tests passed, tie-break by the least bad gap (the worst of the three gaps)
SELECT country,
       tests_passed,
       talent_gap_pct,
       pipeline_gap_pct,
       cost_gap_pct,
       RANK() OVER (ORDER BY tests_passed DESC,
                    LEAST(talent_gap_pct, pipeline_gap_pct, cost_gap_pct) DESC) AS closeness_rank
FROM distances
ORDER BY closeness_rank;
