# SQL Project: Where Should a Data Company Expand in Europe?

## Quick Summary

**Decision:** Which European country should a tech company open its next office in?

**Answer:** Only 2 of 33 countries pass all three tests (talent pool, pipeline and cost): **Estonia and Malta**. Czechia and Slovenia are the closest reserve options, each missing the talent test by only 0.1 points.

**Main caveat:** Both countries are small, so they pass on percentages but have small absolute talent pools. The result also depends on thresholds that are judgment calls, such as the +10% salary cap.

Each question below is collapsed. Click to expand it.

## Description

A tech company wants to expand into a new European country but has no simple way to compare where to open. This project shortlists the countries that pass three tests at once, using 2022 data: a share of ICT specialists and a share of ICT graduates at or above the EU average, and a salary at most 10% above the European median, so the company stays competitive without overpaying.

The comparison uses three Eurostat datasets joined by country. Stack Overflow Developer Survey 2022 data on data analyst salaries is used as a complement, not as a test, because only 6 countries have 20 or more responses. For that reason, the Stack Overflow comparisons in Question 3 use a lower threshold of 10 responses per country. Salaries are not adjusted for cost of living.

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

`01_extract_so_analysts.sql` is only for reference. It shows how the Stack Overflow extract was made from the original survey file, which is not included in this repository.

## Schema Diagram

⚠️ <!-- Add your own schema diagram here, e.g. ![Schema Diagram](assets/images/schema.png) -->

## Database and Tools

* Excel
* DuckDB
* DBeaver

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
| graduates | graduates_ict | Tertiary graduates in ICT (ISCED-F
