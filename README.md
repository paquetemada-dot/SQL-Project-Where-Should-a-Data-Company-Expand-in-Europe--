# SQL Project: Where Should a Data Company Expand in Europe?

## Description

A tech company wants to expand into a new European country but has no simple way to compare where to open. This project shortlists the countries that pass three tests at once, using 2022 data: a share of ICT specialists and a share of ICT graduates above the EU average, and a salary at most 10% above the European median, so the company stays competitive without overpaying.

The comparison uses three Eurostat datasets joined by country. Stack Overflow Developer Survey 2022 data on data analyst salaries is used as a complement, not as a test, because only 6 countries have 20 or more responses. Salaries are not adjusted for cost of living.

## Installation

To run this project on your machine you need DuckDB and an SQL editor such as DBeaver. Then follow the steps below:

1. Create a DuckDB database file (e.g., `projeto.duckdb`).
2. Import the CSV files from the [dataset/clean](dataset/clean) folder into tables, using these names:
   * `so_analysts` from `so_2022_analysts_clean.csv`
   * `earnings` from `eurostat_earn_ses22_49_ict_salaries_2022.csv`
   * `ict_specialists` from `eurostat_isoc_sks_itspt_ict_specialists_2022.csv`
   * `graduates` from `eurostat_educ_uoe_grad02_graduates_2022.csv`
   * `eu_reference` from `eu_reference.csv`
3. Run the queries in the [queries](queries) folder in numerical order.

`01_extract_so_analysts.sql` is only for reference: it shows how the Stack Overflow extract was made from the original survey file, which is not included in this repository.

## Schema Diagram

⚠️ ![Schema Diagram](https://github.com/avishek09/Music-Store-Analysis/assets/75924699/993e1d5d-0ae0-4034-9e20-202a2916c84c)

<!-- ## Usage

Provide instructions and examples for use. Include screenshots as needed.

To add a screenshot, create an `assets/images` folder in your repository and upload your screenshot to it. Then, using the relative filepath, add it to your README using the following syntax:

    ```md
    ![schema](MusicDatabaseSchema.png)
    ``` -->

## Database and Tools

* Excel
* DuckDB
* DBeaver

## License

- **Eurostat:** reuse is authorised with attribution. Source: Eurostat, datasets earn_ses22_49, isoc_sks_itspt and educ_uoe_grad02, accessed 20 November 2026. The data was filtered to selected countries and year (2022).
- **Stack Overflow Developer Survey 2022:** licensed under the ODbL 1.0, © Stack Exchange Inc. The file in the raw folder is a reduced extract (data or business analysts with a valid salary, 1,940 responses), shared under the same license. Original data: github.com/StackExchange/Survey, archive/2022.


## Data Dictionary

⚠️Os nomes das tabelas têm de ser os que usares no DuckDB. Se mudares algum, atualiza esta lista. | Se acrescentares colunas calculadas na análise (por exemplo ict_grad_pct), junta-as aqui.

All data refers to 2022. Empty cells mean the country has no value in the source.

| Table | Column | Description |
|---|---|---|
| so_analysts | country | Country of residence, named as in Eurostat |
| so_analysts | dev_type | Self-reported roles, separated by ";". Every row includes "Data or business analyst" |
| so_analysts | salary_usd | Annual compensation in USD, self-reported, before tax |
| so_analysts | employment | Employment status (full-time, alone or together with freelance) |
| so_analysts | org_size | Number of employees at the respondent's organisation (10 or more) |
| earnings | country | Country name |
| earnings | salary_eur | Mean annual gross earnings in the Information and Communication sector (NACE J), companies with 10+ employees, in euros |
| ict_specialists | country | Country name |
| ict_specialists | ict_specialists_thousand | Employed ICT specialists, in thousand persons |
| ict_specialists | ict_specialists_pct | Employed ICT specialists, as % of total employment |
| graduates | country | Country name |
| graduates | graduates_total | Tertiary graduates (levels 5 to 8), all fields of education |
| graduates | graduates_ict | Tertiary graduates in ICT (ISCED-F 06) |
| eu_reference | metric | Name of the EU-27 benchmark |
| eu_reference | value | EU-27 value for that metric |
| eu_reference | source | Eurostat dataset the value comes from |

## Data Cleaning

All sources were reduced to 2022 and to the European countries present in every dataset. Full log: [docs/data_cleaning.md](docs/data_cleaning.md).

**Stack Overflow (data or business analysts)**
- Kept 32 European countries, full-time employees (including those who also freelance) at organisations with 10 or more employees, to match the Eurostat scope.
- Used ConvertedCompYearly (already in USD) and removed implausible salaries (below 5,000 or above 500,000 USD).
- Final extract: 1,940 to 429 rows.

**Eurostat (earnings, ICT specialists, graduates)**
- Removed aggregate rows (EU-27, euro area). The EU-27 values are kept as benchmarks in a separate table, eu_reference.
- Kept only countries present in all three files.

**Joining the sources**
- Country names match across all files, so country is the join key.
- Final sample: 33 countries. North Macedonia has no Stack Overflow responses.

## Business Questions

### How I defined a "good" country

The goal was to find countries where a company could build a team of ICT professionals, and where those professionals are in demand because the market is balanced. A country passes only if it meets all three tests:

| # | Test | Metric | Threshold |
|---|------|--------|-----------|
| 1 | Talent pool | ICT specialists as a share of total employment (`ict_specialists_pct`) | Above the EU-27 figure of 4.6% (stored in `eu_reference`) |
| 2 | Pipeline | ICT graduates as a share of all graduates (`graduates_ict / graduates_total`) | Above the EU-27 figure of about 4.5% (193,682 / 4,260,058, stored in eu_reference) |
| 3 | Cost | Average annual ICT salary (`salary_eur`) | At most 10% above the median of the 33 country figures |

**Why these thresholds**

- **Talent pool:** a share above the EU-27 figure means there is a workforce available to hire from.
- **Pipeline:** [Your sentence: why does future supply matter?]
- **Cost:** [Your sentence: why does a +10% cap keep the company competitive without overpaying?]

**Why a +10% cap**

[Your sentence: why 10% and not another value?]

### Question 1

**Question:** Which countries pass all three tests: talent pool, pipeline and cost?

**Hypothesis:** At least 5 countries would pass all three tests.

**Result:** Only 2 of the 33 countries pass all three tests: Estonia and Malta.

| Country | ICT specialists (% of employment) | ICT graduates (% of graduates) | Average ICT salary (EUR) |
|---|---|---|---|
| Estonia | 6.6 | 9.59 | 39,170 |
| Malta | 5.0 | 5.76 | 39,711 |

Benchmarks used: EU-27 specialists share of 4.6%, EU-27 graduates share of about 4.55%, and a salary cap of 46,479 EUR (the median of 42,254 EUR plus 10%).

The other 31 countries fail for different reasons:
- 8 pass talent and pipeline but fail only on cost: Austria, Denmark, Finland, Germany, Ireland, Luxembourg, Norway and Sweden.
- 13 pass pipeline and cost but fail only on talent, for example Bulgaria, Czechia, Romania and Spain.
- The remaining 10 fail two or three tests.

**Surprise:** I expected at least 5 countries, not 2. I also expected the selected countries to be larger, with a bigger population and perhaps a higher standard of living (although I did not measure that). The two that pass are small: Estonia has about 44,500 ICT specialists and Malta about 14,300, against about 2.07 million in Germany.

**So what:** The talent and cost tests pull in opposite directions: countries with a large ICT workforce tend to be expensive, and cheaper countries tend to have a smaller one. Only two countries balance both, so the next step is to compare Estonia and Malta on other criteria, such as geographic and political risk and the size of each market.

**Limitation:** The result is sensitive to the thresholds. The talent benchmark is rounded to 4.6%, so Czechia and Slovenia (4.5%) fail by 0.1 points, and the Netherlands misses the pipeline test (4.43% against 4.55%). Shares also hide size: Estonia and Malta pass on percentages, but their absolute talent pools are small. Salaries are not adjusted for cost of living.

<details>
<summary>SQL query</summary>

```sql
SELECT country,
       -- Values behind each test, so the result is not lost
       ict_specialists_pct,
       ROUND(graduates_ict / graduates_total * 100, 2) AS ict_grad_pct,
       salary_eur,
       -- Test 1 (Talent): ICT specialists share vs EU-27 benchmark from eu_reference
       CASE WHEN ict_specialists_pct >=
            (SELECT value FROM eu_reference WHERE metric = 'ict_specialists_pct')
            THEN 'Continues' ELSE 'Does not continue'
       END AS ict_specialist_pct_continue,
       -- Test 2 (Pipeline): ICT graduates share vs EU-27 share (graduates_ict / graduates_total)
       CASE WHEN graduates_ict / graduates_total * 100 >=
            (SELECT value FROM eu_reference WHERE metric = 'graduates_ict')
            / (SELECT value FROM eu_reference WHERE metric = 'graduates_total') * 100
            THEN 'Continues' ELSE 'Does not continue'
       END AS graduates_ict_continue,
       -- Test 3 (Cost): salary at most 10% above the median of all countries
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
### Question 2

[Repeat the same structure]

## Limitations

* The Stack Overflow survey is self-selected, not a random sample. Salaries are self-reported, and analysts who did not report a salary are excluded.
* Eurostat salaries, ICT specialists and ICT graduates cover the whole ICT field, not data analysts specifically. Salaries also cover only companies with 10 or more employees, which leaves out microenterprises and many startups.
* The analysis is a 2022 snapshot, because Eurostat earnings data is only published every four years. Shares (% of employment, % of graduates) show the weight of ICT in a country, not the size of its market.
* Salaries are in euros and are not adjusted for cost of living. [State the USD to EUR exchange rate and its source here.]
* Only countries with at least 20 Stack Overflow responses were compared, so smaller countries are excluded. The full list of countries not covered is in the Data Cleaning section.
* Countries with very low salaries also pass the cost test. This may reflect a less mature ICT market, not an advantage.

## Author

Madalena Pacheco | [LinkedIn](LINK)

Personal project using public data. Not affiliated with or endorsed by any employer.
