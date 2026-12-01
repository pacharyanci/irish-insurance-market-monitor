-- SUB-DIMENSION: Status    key = Status ID
-- Used by: dim_insurer
SELECT 1 AS `Status ID`, 'Active' AS `Status`
UNION ALL
SELECT 2, 'No longer filing'
