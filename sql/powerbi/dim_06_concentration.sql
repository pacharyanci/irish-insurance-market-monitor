-- DIMENSION: Market Concentration    key = Concentration ID   (based on HHI)
SELECT 0 AS `Concentration ID`, 'Not written' AS `Concentration`, NULL AS `HHI From`, NULL AS `HHI To`
UNION ALL
SELECT 1, 'Competitive', 0, 1500
UNION ALL
SELECT 2, 'Moderately concentrated', 1500, 2500
UNION ALL
SELECT 3, 'Highly concentrated', 2500, 10000
