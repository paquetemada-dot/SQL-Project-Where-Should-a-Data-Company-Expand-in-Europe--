SELECT country,
       -- Values behind each test, so the result is not lost
       ict_specialists_pct,
       ROUND(graduates_ict / graduates_total * 100, 2) AS ict_grad_pct,
       salary_eur,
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
       END AS salary_eur_continue,
       -- All three tests at the same time, combined with AND
       CASE WHEN ict_specialists_pct >=
                 (SELECT value FROM eu_reference WHERE metric = 'ict_specialists_pct')
             AND graduates_ict / graduates_total * 100 >=
                 (SELECT value FROM eu_reference WHERE metric = 'graduates_ict')
                 / (SELECT value FROM eu_reference WHERE metric = 'graduates_total') * 100
             AND salary_eur <= (SELECT MEDIAN(salary_eur) FROM earnings) * 1.1
            THEN 'Passes all three' ELSE 'Fails'
       END AS passes_all
-- Start from ICT specialists and join the other two tables by country
FROM ict_specialists
INNER JOIN graduates USING (country)
INNER JOIN earnings USING (country)
-- Countries that pass come first, then alphabetical order
ORDER BY passes_all DESC, country;
