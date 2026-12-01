-- DIMENSION: Balance Sheet Line    key = Line ID   (Line ID = S.02.01 row number, e.g. R0500 -> 500)
-- Links to: subdim_balance_sheet_section (Section ID). Name = the newest name the line was filed under.
SELECT
    CAST(SUBSTRING(x.row_code, 2) AS UNSIGNED) AS `Line ID`,
    x.row_code AS `Line Code`,
    x.item_name AS `Line Item`,
    x.section_id AS `Section ID`,
    x.is_total AS `Is Total`
FROM (
    SELECT b.row_code, b.item_name, b.is_total,
           CASE b.section WHEN 'Assets' THEN 1 WHEN 'Liabilities' THEN 2 ELSE 3 END AS section_id,
           ROW_NUMBER() OVER (PARTITION BY b.row_code ORDER BY b.reporting_year DESC) AS rn
    FROM fact_balance_sheet b
) x
WHERE x.rn = 1
ORDER BY 1
