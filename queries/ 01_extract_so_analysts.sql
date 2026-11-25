-- 01_extract_so_analysts.sql
-- Extracts data or business analysts with a valid salary from the Stack Overflow 2022 survey.
-- "file" is the original results.csv imported into DuckDB.

CREATE OR REPLACE TABLE so_analyst AS
SELECT
    ResponseId,
    Country,
    DevType,
    TRY_CAST(ConvertedCompYearly AS DOUBLE) AS salary_usd,
    YearsCodePro,
    Employment,
    OrgSize
FROM file
WHERE DevType LIKE '%Data or business analyst%'
  AND TRY_CAST(ConvertedCompYearly AS DOUBLE) IS NOT NULL;
