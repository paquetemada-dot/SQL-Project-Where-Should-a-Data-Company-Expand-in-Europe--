# SQL Project: Where Should a Data Company Expand in Europe?

## Description

A tech company wants to expand into a new European country but has no simple way to compare where to open. This project shortlists countries that pass three tests at once, using 2022 data: an ICT specialist share and an ICT graduate share above the EU average, and a salary within ±10% of the European median. The aim is to narrow Europe down to a few markets worth deeper research.

I joined three Eurostat datasets by country and used the Stack Overflow Developer Survey 2022 to look at data analyst salaries. [Add one sentence on what you chose not to do and why.]

## Installation

To run this project on your machine you need DuckDB and an SQL editor such as DBeaver. Then follow the steps below:

1. Create a DuckDB database file (e.g., `projeto.duckdb`).
2. ⚠️Import the CSV files from the [data](https://github.com/O_TEU_USER/NOME_DO_REPO/tree/main/data) folder into tables.
3. ⚠️Run the queries in the [sql](https://github.com/O_TEU_USER/NOME_DO_REPO/tree/main/sql) folder in numerical order.

## Schema Diagram

⚠️ ![Schema Diagram](https://github.com/avishek09/Music-Store-Analysis/assets/75924699/993e1d5d-0ae0-4034-9e20-202a2916c84c)

<!-- ## Usage

Provide instructions and examples for use. Include screenshots as needed.

To add a screenshot, create an `assets/images` folder in your repository and upload your screenshot to it. Then, using the relative filepath, add it to your README using the following syntax:

    ```md
    ![schema](MusicDatabaseSchema.png)
    ``` -->

## Database and Tools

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
All sources were reduced to 2022 and to European countries present in every dataset. Full log:[docs/data_cleaning.md](docs/data_cleaning.md)

**Stack Overflow (data or business analysts)**
- Kept only full-time employees at organisations with 10 or more employees, to match the Eurostat scope. [X rows removed]
- Used ConvertedCompYearly (already in USD) instead of CompTotal, which is in each respondent's local currency.
- Removed implausible salaries (below [X] or above [Y] USD). [N rows removed]
- Removed non-European countries and kept only countries with at least [N] responses. [N countries kept]
- Standardised country names to match Eurostat (for example, "United Kingdom of Great Britain and Northern Ireland").

**Eurostat (earnings, ICT specialists, graduates)**
- Removed aggregate rows (EU-27, euro area) and non-European countries.
- Kept only the 2022 values and the Total column for earnings.
- Calculated ICT graduates as a share of all graduates (ict_grad_pct).
- Countries with no data in a source were excluded. [list]

**Joining the sources**
- Built a single country table with standard names, used as the join key for all datasets.
- Final sample: [N] countries present in all sources.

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
* Eurostat salaries cover the whole Information and Communication sector (NACE J), not data analysts specifically, and only companies with 10 or more employees, which leaves out microenterprises and many startups.
* Eurostat earnings data (SES) is only published every four years, so all sources are aligned to 2022.
* Salaries are not adjusted for cost of living, and Stack Overflow (USD) and Eurostat (euros) use different currencies. [Add the 2022 exchange rate if both are compared.]
* Only countries with at least [N] Stack Overflow responses were compared, so smaller countries are excluded. Countries not covered: Albania (no ICT specialists data), Turkey (no earnings data), Liechtenstein (only in the graduates data), and the United Kingdom, Montenegro and Georgia (no values in the Eurostat files).
* The "above average" criteria use the official EU-27 figures from Eurostat, which are weighted by size. The median salary is calculated across [the N countries in the final comparison], with each country counting equally.

## Author

Madalena Pacheco | [LinkedIn](LINK)

Personal project using public data. Not affiliated with or endorsed by any employer.
