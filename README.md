# SQL Project: Where Should a Data Company Expand in Europe?

## Quick Summary

**Decision:** Which European country should a tech company open its next office in?

**Answer:** Only 2 of 33 countries pass all three tests (talent pool, pipeline and cost): **Estonia and Malta**. Czechia and Slovenia are the closest reserve options, each missing the talent test by only 0.1 points.

**Main limitation:** Both countries are small, so they pass on percentages but have small absolute talent pools. The result also depends on thresholds that are judgment calls, such as the +10% salary cap.

Each question below is in the "Business Questions" section, click it to explore further.

## Description

A tech company wants to expand into a new European country but has no simple way to compare where to open. This project shortlists the countries that pass three tests at once, using 2022 data: a share of ICT specialists and a share of ICT graduates at or above the EU average, and a salary at most 10% above the European median, so the company stays competitive without overpaying.

The comparison uses three Eurostat datasets joined by country. Stack Overflow Developer Survey 2022 data on data analyst salaries is used as a complement, not as a test, because only 6 countries have 20 or more responses. For that reason, the Stack Overflow comparisons in Question 3 use a lower threshold of 10 responses per country. Salaries are not adjusted for cost of living.

## Installation

To run this project on your machine you need DuckDB and an SQL editor such as DBeaver. Then follow the steps below:

1. Create a DuckDB database file (e.g., `projeto.duckdb`).
2. Import the CSV files from the [dataset/clean](dataset/clean) folder into tables, using these names:
   * `so_analysts` from `clean_so_analyst_2022.csv`
   * `earnings` from `clean_eurostat_earn_ses22_49_ict_salaries_2022.csv`
   * `ict_specialists` from `clean_eurostat_isoc_sks_itspt_ict_specialists_2022.csv`
   * `graduates` from `clean_eurostat_educ_uoe_grad02_graduates_2022.csv`
   * `eu_reference` from `clean_eurostat_isoc_sks_itspt_ict_specialists_reference_2022.csv`
3. Run the queries in the [queries](queries) folder in numerical order.

## Schema Diagram

All tables are joined by `country`. `eu_reference` is not joined, the queries read its values with subqueries by metric name.

![Schema Diagram](docs/europe_expansion_schema.png)

## Database and Tools

* Excel
* DuckDB
* DBeaver
* Power BI

## License

- **Eurostat:** Reuse is authorized with attribution. Source: Eurostat, datasets earn_ses22_49, isoc_sks_itspt and educ_uoe_grad02, accessed November 20, 2026. The data was filtered to selected countries and year (2022).
- **Stack Overflow Developer Survey 2022:** Licensed under the ODbL 1.0, © Stack Exchange Inc. The file in the raw folder is a reduced extract (data or business analysts with a valid salary, 1,940 responses), shared under the same license. The clean file used in the analysis has 429 rows. Original data: github.com/StackExchange/Survey, archive/2022.

## Data Dictionary

All data refers to 2022. Empty cells mean the country has no value in the source. This only happens in `ict_specialists` and `graduates`, for the United Kingdom, Montenegro and Georgia.

### Source tables

| Table | Column | Description |
|---|---|---|
| so_analysts | country | Country of residence, named as in Eurostat |
| so_analysts | dev_type | Self-reported roles, separated by ";". Every row includes "Data or business analyst" |
| so_analysts | salary_usd | Annual compensation in USD, self-reported, before tax |
| so_analysts | employment | Employment status (full-time, alone or together with freelance) |
| so_analysts | org_size | Size band of the respondent's organization, as text (e.g., "20 to 99 employees"). The smallest band is 10 to 19 |
| earnings | country | Country name |
| earnings | salary_eur | Mean annual gross earnings in the Information and Communication sector (NACE J), companies with 10+ employees, in euros |
| ict_specialists | country | Country name |
| ict_specialists | ict_specialists_thousand | Employed ICT specialists, in thousand persons |
| ict_specialists | ict_specialists_pct | Employed ICT specialists, as % of total employment |
| graduates | country | Country name |
| graduates | graduates_total | Tertiary graduates (levels 5 to 8), all fields of education, in persons |
| graduates | graduates_ict | Tertiary graduates in ICT (ISCED-F 06), in persons |
| eu_reference | metric | Name of the EU-27 benchmark `ict_specialists_pct`, `ict_specialists_thousand`, `graduates_total` or `graduates_ict` |
| eu_reference | value | EU-27 value for that metric. `ict_specialists_thousand` is stored for reference but not used in the queries |
| eu_reference | source | Eurostat dataset the value comes from |

### Calculated columns (query outputs, not stored in the tables)

| Query | Column | Description |
|---|---|---|
| Question 1 | ict_grad_pct | ICT graduates as % of all graduates `graduates_ict / graduates_total * 100`, rounded to 2 decimals |
| Question 1 | ict_specialist_pct_continue | Test 1 (Talent) "Continues" if `ict_specialists_pct` is at or above the EU-27 figure, otherwise "Does not continue" |
| Question 1 | graduates_ict_continue | Test 2 (Pipeline) "Continues" if `ict_grad_pct` is at or above the EU-27 share, otherwise "Does not continue" |
| Question 1 | salary_eur_continue | Test 3 (Cost) "Continues" if `salary_eur` is at most 10% above the median of all countries, otherwise "Does not continue" |
| Question 1 | passes_all | "Passes all three" if all three tests are met, otherwise "Fails" |
| Question 2 | talent_limit, pipeline_limit, cost_limit | Limit used for each test The EU-27 specialists share, the EU-27 graduates share, and the median salary plus 10% |
| Question 2 | tests_passed | Number of tests passed, from 0 to 3 |
| Question 2 | talent_gap_pct, pipeline_gap_pct, cost_gap_pct | Distance to each limit as % of the limit. Positive means the country passes with room, negative means it fails. For cost the sign is reversed, because a lower salary is better |
| Question 2 | closeness_rank | Rank by tests passed, with ties broken by the worst of the three gaps |
| Question 3 | responses, responses_all, responses_seg | Number of Stack Overflow responses in the country (all analysts, or the data professionals segment) |
| Question 3 | so_median_eur, median_all, median_seg | Median Stack Overflow salary in EUR (USD divided by 1.0530), for all analysts or for the segment |
| Question 3 | eurostat_eur | Eurostat `salary_eur`, shown next to the Stack Overflow median |
| Question 3 | gap_pct | Stack Overflow median minus Eurostat salary, as % of the Eurostat salary. Negative means Stack Overflow is lower |
| Question 3 | rank_all, rank_seg | Rank of the country by median salary, for all analysts or for the segment |

## Data Cleaning

All sources were reduced to 2022 and to the European countries present in every dataset. Full log: [docs/data_cleaning.md](docs/data_cleaning.md).

**Stack Overflow (data or business analysts)**
- Kept 32 European countries, full-time employees (including those who also freelance) at organizations with 10 or more employees, to match the Eurostat scope.
- Used ConvertedCompYearly (already in USD) and removed implausible salaries (below 5,000 or above 500,000 USD).
- Raw extract: 1,940 rows. Final clean file after these filters: 429 rows.

**Eurostat (earnings, ICT specialists, graduates)**
- Removed aggregate rows (EU-27, euro area). The EU-27 values are kept as benchmarks in a separate table, eu_reference.
- Kept only countries present in all three files.

**Joining the sources**
- Country names match across all files, so country is the join key.
- Final sample: 33 countries. North Macedonia has no Stack Overflow responses.

## Business Questions

The interactive Power BI report, with all 33 countries, is in [Power BI report](powerbi/1.%20Where%20Should%20a%20Data%20Company%20Expand%20in%20Europe.pbix). Open it in Power BI Desktop. The data is embedded in the file.

### How I defined a "good" country

The goal was to find countries where a company could build a team of ICT professionals, and where those professionals are in demand because the market is balanced. A country passes only if it meets all three tests:

| # | Test | Metric | Threshold |
|---|------|--------|-----------|
| 1 | Talent pool | ICT specialists as a share of total employment (`ict_specialists_pct`) | At or above the EU-27 figure of 4.6% (stored in `eu_reference`) |
| 2 | Pipeline | ICT graduates as a share of all graduates (`graduates_ict / graduates_total`) | At or above the EU-27 figure of about 4.55% (193,682 / 4,260,058, stored in `eu_reference`) |
| 3 | Cost | Average annual ICT salary (`salary_eur`) | At most 10% above the median of the 33 country figures |


**Why these thresholds**

- **Talent pool:** A share at or above the EU-27 figure means there is a workforce available to hire from.
- **Pipeline:** The talent pool test only shows who is employed today. A country with many ICT specialists but few ICT graduates may struggle to keep that workforce growing, so the company could find hiring harder over time. This test checks that new qualified people keep entering the market.
- **Cost:** The company wants to hire skilled people without paying far above the market. A salary much higher than the median makes a team expensive to build. Using the median of the 33 countries as the reference keeps one very expensive country from distorting the limit.

**Why a +10% cap**

The 10% is a judgment call, not a value derived from the data. I allowed a small margin above the median so that countries only slightly above it are not excluded for a small difference. A different margin could change the shortlist, so this is listed as a limitation of the analysis.

<details>
<summary><b>Question 1: Which countries pass all three tests?</b></summary>

<br>

**Hypothesis:** At least 5 countries would pass all three tests.

**Result:** Only 2 of the 33 countries pass all three tests: Estonia and Malta.

| Country | ICT specialists (% of employment) | ICT graduates (% of graduates) | Average ICT salary (EUR) |
|---|---|---|---|
| Estonia | 6.6 | 9.59 | 39,170 |
| Malta | 5.0 | 5.76 | 39,711 |

*Benchmarks used: EU-27 specialists share of 4.6%, EU-27 graduates share of about 4.55%, and a salary cap of 46,479 EUR (the median of 42,254 EUR plus 10%).*

The other 31 countries fail for different reasons:

| Where they fail | Countries | Examples |
|---|---|---|
| Cost only | 8 | Austria, Denmark, Finland, Germany, Ireland, Luxembourg, Norway, Sweden |
| Talent only | 13 | Bulgaria, Czechia, Romania, Spain |
| Two or three tests | 10 | 8 pass only one test and 2 pass none (see Question 2) |

**Surprise:** I expected at least 5 countries, not 2. I also expected the selected countries to be larger, with a bigger population and perhaps a higher standard of living (although I did not measure that). The two that pass are small: Estonia has about 44,500 ICT specialists and Malta about 14,300, against about 2.07 million in Germany.

**So what:** The talent and cost tests pull in opposite directions: Countries with a large ICT workforce tend to be expensive, and cheaper countries tend to have a smaller one. Only two countries balance both, so the next step is to compare Estonia and Malta on other criteria, such as geographic and political risk and the size of each market.

<img width="1203" height="591" alt="image" src="https://github.com/user-attachments/assets/ea5fce4f-50f7-41c8-bc2a-0e528b316ee3" />


**Limitation:**
- The result is sensitive to the thresholds. The talent benchmark is rounded to 4.6%, so Czechia and Slovenia (4.5%) fail by 0.1 points, and the Netherlands misses the pipeline test (4.43% against 4.55%).
- The +10% salary cap is a judgment call and was not tested against other values.
- Shares hide size: Estonia and Malta pass on percentages, but their absolute talent pools are small.
- Salaries are not adjusted for cost of living.

<details>
<summary>SQL query</summary>

```sql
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
```

</details>

(Full file: [02_question1_shortlist_countries.sql](queries/02_question1_shortlist_countries.sql))

</details>

<details>
<summary><b>Question 2: Which countries come closest to passing, and which test do they miss?</b></summary>

<br>

**Hypothesis:** Few countries would be close to passing, since only 2 countries fit all three tests perfectly.

**Result:** Many countries came close. 21 of the 33 countries pass two of the three tests, and 7 of them miss the third by less than 10% of the limit. That gives several options to consider if the ideal countries are not chosen.

| Passes | Countries |
|---|---|
| 3 tests | 2 |
| 2 tests | 21 |
| 1 test | 8 |
| 0 tests | 2 |

The closest countries, ranked by tests passed and then by their worst gap. Gaps are shown as % of the limit: Positive means the country passes with room, negative means it fails.

| Rank | Country | Tests passed | Talent gap (%) | Pipeline gap (%) | Cost gap (%) |
|---|---|---|---|---|---|
| 1 | Estonia | 3 | 43.5 | 110.9 | 15.7 |
| 2 | Malta | 3 | 8.7 | 26.7 | 14.6 |
| 3 (tie) | Czechia | 2 | -2.2 | 20.5 | 17.6 |
| 3 (tie) | Slovenia | 2 | -2.2 | 4.5 | 8.7 |
| 5 (tie) | Latvia | 2 | -4.3 | 19.4 | 30.7 |
| 5 (tie) | Lithuania | 2 | -4.3 | 9.8 | 9.1 |
| 7 (tie) | Slovakia | 2 | -6.5 | 5.1 | 33.4 |
| 7 (tie) | Spain | 2 | -6.5 | 15.0 | 15.2 |
| 9 | Hungary | 2 | -8.7 | 49.6 | 42.7 |

What the 21 countries that pass two tests miss:

| Test missed | Countries | How far from the limit |
|---|---|---|
| Talent only | 13 | 7 of them by less than 10% (Czechia, Slovenia, Latvia, Lithuania, Slovakia, Spain, Hungary) |
| Cost only | 8 | By 30.9% or more (Sweden, Finland, Germany, Austria, Luxembourg, Denmark, Norway, Ireland) |
| Pipeline only | 0 | n/a |

**Surprise:** I expected few close countries, but 7 miss the talent test by less than 10% of the limit. The two kinds of failure are also very different: Talent misses are small, while cost misses are large, and no country fails only the pipeline test.

**So what:** Czechia and Slovenia are the closest reserve options, each 2.2% below the talent limit. The countries that miss only on cost are structurally expensive, so they are unlikely to become viable even if the cost cap is relaxed.

<img width="1197" height="597" alt="image" src="https://github.com/user-attachments/assets/03051275-c1f8-4537-b7ae-ed6b8b1d449b" />

**Limitation:**
- Georgia, Montenegro and the United Kingdom appear in at least one of the other two Eurostat tables but not in the earnings table. The `INNER JOIN` leaves them out, so they were never tested and only 33 countries are ranked.
- Talent shares are published with one decimal, so a gap of 0.1 points (2.2% of the limit) is within rounding. Czechia, Slovenia, Latvia and Lithuania could pass or fail with slightly different data.
- The ranking treats the three tests as equally important, and uses the worst gap to break ties. This is a judgment call, and a company that values cost more than talent could rank the countries differently.

<details>
<summary>SQL query</summary>

```sql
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
           ROUND((cost_limit - salary_eur) / cost_limit * 100, 1) AS cost_gap_pct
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
```

</details>

(Full file: [03_question2_closest_to_passing.sql](queries/03_question2_closest_to_passing.sql))

</details>

<details>
<summary><b>Question 3: If we look only at data professionals, does the country ranking by salary change?</b></summary>

<br>

This question looks specifically at people who work with data, while Questions 1 and 2 use ICT-wide figures. It uses two groups from the Stack Overflow survey: **all analysts** are the respondents who selected "Data or business analyst", and **data professionals** are the subset who also selected data scientist or data engineer. It tests whether the cost picture holds for the profile the company is most likely to hire.

**Hypothesis:** The median salary of data professionals would be higher than that of all analysts, and the difference would be large enough to change the order of the countries in the salary ranking.

**Result:** Mostly no. Among the 7 countries with at least 10 responses in both groups, the top four (Netherlands, Germany, Sweden and Spain) keep the same positions. Italy rises one place (6th to 5th) and France falls from 4th to 6th. Poland stays 7th.

| Country | Median, all analysts (EUR) | Median, data professionals (EUR) | Rank, all | Rank, data professionals |
|---|---|---|---|---|
| Netherlands | 66,838 | 73,790 | 1 | 1 |
| Germany | 65,829 | 72,923 | 2 | 2 |
| Sweden | 54,986 | 57,880 | 3 | 3 |
| Spain | 40,510 | 45,575 | 4 (tie) | 4 |
| Italy | 34,434 | 42,536 | 6 | 5 |
| France | 40,510 | 42,029 | 4 (tie) | 6 |
| Poland | 32,940 | 31,624 | 7 | 7 |

Data professionals earn more than the average analyst in 6 of the 7 countries, by 4% to 24%. Poland is the exception, 4% lower.

I also compared the Stack Overflow median with the Eurostat salary, for the 12 countries with at least 10 responses. The two sources are within 10% of each other in 6 of them (Netherlands, Norway, Spain, Poland, Germany and Sweden). The gap is larger in Switzerland, Belgium, Slovenia, Italy, Greece and France, up to 28.5% below Eurostat in France.

**Surprise:** The ranking is very stable. The segment changes how much is paid, but barely changes the order of the countries.

**So what:** Estonia and Malta cannot be checked with this data. Among the reserve countries, only Spain has enough responses in the data professionals segment, so the premium cannot be confirmed for the others.

<img width="1201" height="577" alt="image" src="https://github.com/user-attachments/assets/bb05d241-0d34-4fe3-ab48-028cd2c25431" />

**Limitation:**
- "Data professionals" means analysts who also list a data scientist or data engineer role. This is my definition, and a different one could change the result.
- Only 7 countries have at least 10 responses in the segment, and some medians rest on very few people (Sweden has 10, Italy has 11).
- Spain and France have the same overall median (40,510 EUR), so France's fall from 4th to 6th partly reflects how that tie breaks.
- Neither shortlisted country has enough responses: Estonia has 1 response and Malta has 2, so Stack Overflow cannot validate them. Among the reserve countries, only Spain has at least 10 responses in the segment, and Slovenia appears only in the comparison with Eurostat, where the two sources differ by more than 10%.
- Stack Overflow measures self-reported total compensation, including bonuses, before tax. Eurostat measures something different, and compares a median with an average, so the gaps show scale and not an exact validation.
- Salaries were converted from USD to EUR at 1.0530 USD per EUR (ECB euro foreign exchange reference rate, average from January 3 to December 30, 2022).

<details>
<summary>SQL query</summary>

```sql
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
```

</details>

(Full file: [04_question3_segment_ranking.sql](queries/04_question3_segment_ranking.sql))

</details>

## Limitations

### Eurostat
* Salaries, ICT specialists and ICT graduates cover the whole ICT field, not data analysts specifically.
* Salaries only cover companies with 10 or more employees, which leaves out microenterprises and many startups.
* The analysis is a 2022 snapshot, because Eurostat earnings data is only published every four years.
* Shares (% of employment, % of graduates) show the weight of ICT in a country, not the size of its market.
* Salaries are in euros and are not adjusted for cost of living.

### Stack Overflow
* The survey is self-selected, not a random sample.
* Salaries are self-reported, and analysts who did not report a salary are excluded.
* Salaries are in USD and were converted to EUR at 1.0530 USD per EUR (ECB euro foreign exchange reference rate, average from January 3 to December 30, 2022).
* Comparisons only include countries with at least 10 responses. A threshold of 20 would leave only 6 countries, so smaller countries are excluded from those comparisons.

### Interpretation
Countries with very low salaries also pass the cost test. This may reflect a less mature ICT market, not an advantage.

**A note on Portugal.** Portugal is my home country, so I checked how it performs. It passes only the cost test, with an average ICT salary of 35,317 EUR, 24.0% below the limit. It misses the talent test by 0.1 points (4.5% against 4.6%) and the pipeline test by a wide margin (2.53% of graduates in ICT against 4.55%). Czechia and Slovenia have the same talent gap but pass the pipeline test, which is why they appear in Question 2 and Portugal does not. This suggests that Portugal's main constraint is the flow of new ICT graduates rather than the current workforce, and, as above, its low salary may reflect a less mature ICT market rather than an advantage.

## Author

Madalena Pacheco | [LinkedIn](https://www.linkedin.com/in/madalenapacheco18)

© 2026 Madalena Pacheco. All rights reserved. Shared for viewing only, see the LICENSE file. Third-party data keeps its original license (see License section).

Personal project using public data. Not affiliated with or endorsed by any employer.

**How I used AI:** 
I wrote the analysis, queries and findings myself. I used Claude to review my drafts, structure the README, check numbers against the output files, and guide me through building the Power BI report (chart choices, DAX and Power Query steps, troubleshooting).
