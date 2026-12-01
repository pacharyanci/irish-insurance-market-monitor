-- FACT: Balance Sheet  (numbers only)
-- One row per insurer, year and S.02.01 line (EUR). Use Is Total in dim_balance_sheet_line to avoid double counting.
-- Keys: Insurer ID -> dim_insurer, Year -> dim_year, Line ID -> dim_balance_sheet_line
SELECT
    b.institution_number AS `Insurer ID`,
    b.reporting_year AS `Year`,
    CAST(SUBSTRING(b.row_code, 2) AS UNSIGNED) AS `Line ID`,
    ROUND(b.amount_eur, 2) AS `Amount`
FROM fact_balance_sheet b
