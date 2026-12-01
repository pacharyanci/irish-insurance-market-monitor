-- SUB-DIMENSION: Region    key = Region ID
-- Used by: dim_country
SELECT 1 AS `Region ID`, 'Ireland' AS `Region`
UNION ALL
SELECT 2, 'United Kingdom'
UNION ALL
SELECT 3, 'Other EEA'
UNION ALL
SELECT 4, 'Rest of world'
