# SQL Project: Where Should a Data Company Expand in Europe?

## Description

A tech company wants to expand into a new European country but has no simple way to compare where to open. This project shortlists the countries that pass three tests at once, using 2022 data: a share of ICT specialists and a share of ICT graduates above the EU average, and a salary within ±10% of the European median.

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

<details>
<summary>Table: [table_name]</summary>

| File | Description | Unit | Period | Gross / net |
|---|---|---|---|---|
| so_2022_analysts_extract.csv | Stack Overflow responses from data or business analysts | USD per year (salary_usd) | Annual | Self-reported, before tax |
| earn_ses22_49 | Mean annual earnings in the Information and Communication sector (NACE J), companies with 10+ employees | Euro | Annual | Gross |
| isoc_sks_itspt | Employed ICT specialists | % of total employment (main) and thousand persons | Annual | Not applicable |
| educ_uoe_grad02 | Tertiary graduates, total and in ICT (ISCED-F 06) | Number of graduates | Annual | Not applicable |

</details>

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

### Question 1

**[Write the question in one sentence.]**

**Result:** [table or chart]

**Insight:** [one sentence on what the numbers say]

<details>
<summary>SQL query</summary>

```sql
-- Paste your query here
```

</details>

(Full file: [04_pergunta1_emprego_tic.sql](LINK))

### Question 2

[Repeat the same structure]

## Limitations

* The Stack Overflow survey is self-selected, not a random sample. Salaries are self-reported, and analysts who did not report a salary are excluded.
* Eurostat salaries, ICT specialists and ICT graduates cover the whole ICT field, not data analysts specifically. Salaries also cover only companies with 10 or more employees, which leaves out microenterprises and many startups.
* The analysis is a 2022 snapshot, because Eurostat earnings data is only published every four years. Shares (% of employment, % of graduates) show the weight of ICT in a country, not the size of its market.
* Salaries are in euros and are not adjusted for cost of living. [If Stack Overflow salaries (USD) are compared with Eurostat, add the exchange rate used.]
* Only countries with at least [N] Stack Overflow responses were compared, so smaller countries are excluded. The full list of countries not covered is in the Data Cleaning section.

## Author

Madalena Pacheco | [LinkedIn](LINK)

Personal project using public data. Not affiliated with or endorsed by any employer.
