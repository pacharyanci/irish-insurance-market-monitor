-- step_order: 20
-- target_table: dim_filing
-- layer: dimension
-- primary_key: institution_number, reporting_year
-- description: The filing used for each insurer and year (the latest year-end if an insurer filed twice in one year)
SELECT
    institution_number,
    reporting_year,
    MAX(reporting_date)                                 AS reporting_date,
    MONTH(MAX(reporting_date))                          AS year_end_month,
    CASE WHEN MONTH(MAX(reporting_date)) = 12 AND DAY(MAX(reporting_date)) = 31
         THEN 1 ELSE 0 END                              AS is_calendar_year_end,
    MAX(type_code)                                      AS type_code,
    COUNT(DISTINCT reporting_date)                      AS filings_in_year
FROM inssource
WHERE problem IS NULL
GROUP BY institution_number, reporting_year
