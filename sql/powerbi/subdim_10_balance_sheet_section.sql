-- SUB-DIMENSION: Balance Sheet Section    key = Section ID
-- Used by: dim_balance_sheet_line
SELECT 1 AS `Section ID`, 'Assets' AS `Section`
UNION ALL
SELECT 2, 'Liabilities'
UNION ALL
SELECT 3, 'Excess of assets over liabilities'
