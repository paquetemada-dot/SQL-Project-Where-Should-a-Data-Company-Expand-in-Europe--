# Data Cleaning Log

Sources: Eurostat (earn_ses22_49, isoc_sks_itspt, educ_uoe_grad02), extracted on 20/11/2026, and the Stack Overflow Developer Survey 2022. All raw files are kept unchanged in dataset/raw. Cleaned files are in dataset/clean.

Tools: The Stack Overflow extraction was done in SQL (DuckDB). All other cleaning was done in Excel and exported as CSV UTF-8.

## Common steps for all Eurostat files

* Removed the Summary and Flags sheets from the clean files (the raw files keep them), the metadata rows at the top, the "TIME" and "GEO (Labels)" rows, the footer ("Special value" and ": not available") and the empty rows at the end.
* Merged the two data sheets of the ICT specialists and graduates files into one CSV each. Both sheets had the same countries in the same order.
* Replaced ":" with an empty cell, where present.
* Set the value columns to numeric format, without thousands separator, quotes or trailing ".0".
* Used snake_case column names, with country as the key in every file.
* Compared all values with the raw files, they match.

## Stack Overflow (data or business analysts)

Output: [dataset/clean/clean_so_analyst_2022.csv](../dataset/clean/clean_so_analyst_2022.csv)

* Extracted the analysts from the original results.csv (104 MB): Only respondents whose roles include "Data or business analyst" and with a valid salary. 1,940 rows. Query saved as [queries/01_extract_so_analysts.sql](../queries/01_extract_so_analysts.sql)
* Removed the YearsCodePro column, because it is not used in the analysis.
* Kept only the 32 European countries that are also in the Eurostat files: 1,940 to 597 rows. North Macedonia has no responses.
* Renamed "Czech Republic" to "Czechia" to match Eurostat (14 rows renamed, 8 remaining after the later filters).
* Kept only "Employed, full-time" and "Employed, full-time" combined with freelance. Removed freelance-only and part-time respondents: 597 to 496 rows.
* Removed "Just me", "2 to 9 employees" and "I don’t know" in OrgSize, so that only companies with 10 or more employees remain, as in Eurostat: 496 to 446 rows.
* Removed salaries below 5,000 or above 500,000 USD, which are likely errors or local currency recorded as USD: 446 to 429 rows (17 removed). The remaining range is 5,629 to 473,496 USD.
* Used salary_usd, which comes from ConvertedCompYearly (USD), not CompTotal. Set it to whole numbers (no trailing ".0").
* Kept DevType unfiltered: Every row already includes "Data or business analyst", and keeping only exclusive analysts would leave about 28 rows.
* Checked ResponseId: No duplicates. Then removed the column, because it is not needed for the analysis.
* Renamed the columns to country, dev_type, salary_usd, employment and org_size.
* Checked country names: No extra spaces, no empty values, and every name matches the Eurostat files (test join: 0 rows with missing values).
* Final extract: 429 rows across 32 countries. Only 6 countries have 20 or more responses (Germany, Poland, Netherlands, France, Spain and Italy). Switzerland has 19.

## Earnings (earn_ses22_49)

Output: [dataset/clean/clean_eurostat_earn_ses22_49_ict_salaries_2022.csv](../dataset/clean/clean_eurostat_earn_ses22_49_ict_salaries_2022.csv)

Scope: Annual gross earnings, Information and communication (NACE J), companies with 10+ employees, euros, 2022.

* Removed 3 aggregate rows (EU-27, Euro area 20, Euro area 19): 37 to 34 rows.
* Removed Albania, because it has no ICT specialists data: 34 to 33 rows.
* Checked the Flags sheet: No flagged values.
* Kept only the Total column and renamed the columns to country and salary_eur.
* Set salary_eur to plain numbers (no € symbol).

## ICT specialists (isoc_sks_itspt)

Output: [dataset/clean/clean_eurostat_isoc_sks_itspt_ict_specialists_2022.csv](../dataset/clean/clean_eurostat_isoc_sks_itspt_ict_specialists_2022.csv)

Unit: thousand persons and % of total employment. Year: 2022.

* Columns: Country, ict_specialists_thousand and ict_specialists_pct.
* Removed the EU-27 aggregate row and moved its values (4.6% and 9,370.1 thousand) into eu_reference: 37 to 36 rows.
* Removed Turkey, because it has no earnings data: 36 to 35 rows (33 with data).
* The United Kingdom and Montenegro have no values.
* Flags (raw sheets "Flags 1" and "Flags 2", identical): (e) estimated: Ireland, Croatia, Italy, Hungary, Romania, Iceland, Bosnia and Herzegovina (and the EU-27 value). (d) definition differs: Spain, France. Values kept as reported.

## Graduates (educ_uoe_grad02)

Output: [dataset/clean/clean_eurostat_educ_uoe_grad02_graduates_2022.csv](../dataset/clean/clean_eurostat_educ_uoe_grad02_graduates_2022.csv)

Unit: Number of graduates, tertiary education (levels 5 to 8), both sexes. Year: 2022.

* Columns: Country, graduates_total (all fields of education) and graduates_ict (ISCED-F 06, Information and communication technologies).
* Removed the EU-27 and EU-28 rows and moved the EU-27 values (4,260,058 total graduates and 193,682 ICT graduates) into eu_reference: 41 to 39 rows.
* Removed Albania, Liechtenstein and Turkey, because they are not in all three Eurostat files: 39 to 36 rows (33 with data).
* The United Kingdom, Montenegro and Georgia have no values.
* Flags (raw sheets "Flags 1" and "Flags 2"): (d) definition differs: Ireland in both sheets, and Poland in the ICT sheet. Poland's ICT value is also (e) estimated. Values kept as reported.

## EU reference (eu_reference)

Output: [dataset/clean/clean_eurostat_isoc_sks_itspt_ict_specialists_reference_2022.csv](../dataset/clean/clean_eurostat_isoc_sks_itspt_ict_specialists_reference_2022.csv)

* Created a new table with the EU-27 values taken out of the country files, so they cannot enter the join as a country.
* Four rows: ict_specialists_pct (4.6), ict_specialists_thousand (9,370.1), graduates_total (4,260,058) and graduates_ict (193,682).
* Each row has a source column (Eurostat dataset, EU-27, 2022). The ICT specialists values are marked as estimated.
* Checked the four values against the EU-27 rows of the raw files, they match.

## Joining the sources

* Country names match across all files, so country is the join key.
* A test join of earnings, ICT specialists and graduates returns 33 rows with no missing values.
* Final Eurostat sample: 33 countries with data in all three files.
* Countries not covered: Albania (no ICT specialists data), Turkey (no earnings data), Liechtenstein (only in the graduates data), and the United Kingdom, Montenegro and Georgia (no values).
* North Macedonia is in the Eurostat files but has no Stack Overflow responses, so it will have no analyst salary.
