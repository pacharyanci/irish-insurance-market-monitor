-- SUB-DIMENSION: Business Type    key = Business Type ID
-- Used by: dim_product_group, fact_insurer_performance, fact_premium_by_country
SELECT 1 AS `Business Type ID`, 'Non-life' AS `Business Type`
UNION ALL
SELECT 2, 'Life'
