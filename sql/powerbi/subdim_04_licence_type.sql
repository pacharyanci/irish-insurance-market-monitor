-- SUB-DIMENSION: Licence Type    key = Licence Type ID   (the insurer's CBI licence)
-- Used by: dim_insurer
SELECT 1 AS `Licence Type ID`, 'Non-life' AS `Licence Type`
UNION ALL
SELECT 2, 'Life'
UNION ALL
SELECT 3, 'Reinsurance'
