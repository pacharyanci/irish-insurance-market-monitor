-- step_order: 120
-- target_table: fact_balance_sheet
-- layer: fact
-- primary_key: institution_number, reporting_year, row_code
-- description: S.02.01 Solvency II balance sheet: every asset and liability line by insurer and year
SELECT
    s.institution_number,
    s.reporting_year,
    s.row_code,
    CASE WHEN s.row_code <= 'R0500' THEN 'Assets'
         WHEN s.row_code <= 'R0900' THEN 'Liabilities'
         ELSE 'Excess of assets over liabilities' END   AS section,
    s.row_name                                          AS item_name,
    s.row_full_name                                     AS item_full_name,
    CASE WHEN s.row_code IN ('R0500', 'R0900', 'R1000') THEN 1 ELSE 0 END AS is_total,
    s.value_eur                                         AS amount_eur
FROM inssource s
JOIN dim_filing f
  ON  f.institution_number = s.institution_number
  AND f.reporting_year     = s.reporting_year
  AND f.reporting_date     = s.reporting_date
WHERE s.template_code = 'S.02.01.02'
  AND s.col_code = 'C0010'
  AND s.problem IS NULL
