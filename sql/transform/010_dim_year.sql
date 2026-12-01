-- step_order: 10
-- target_table: dim_year
-- layer: dimension
-- primary_key: reporting_year
-- description: One row per reporting year in the data
SELECT DISTINCT
    reporting_year,
    CAST(reporting_year AS CHAR(4)) AS year_label
FROM inssource
WHERE problem IS NULL
