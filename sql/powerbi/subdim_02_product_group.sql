-- SUB-DIMENSION: Product Group    key = Product Group ID   (e.g. Motor, Property, Savings & pensions)
-- Used by: dim_product.  Links up to subdim_business_type.
SELECT
    g.product_group_id AS `Product Group ID`,
    g.product_group AS `Product Group`,
    CASE WHEN MIN(p.business_type) = 'Non-life' THEN 1 WHEN MIN(p.business_type) = 'Life' THEN 2 END AS `Business Type ID`
FROM (SELECT product_group, ROW_NUMBER() OVER (ORDER BY MIN(display_order)) AS product_group_id FROM dim_product GROUP BY product_group) g
JOIN dim_product p ON p.product_group = g.product_group
GROUP BY g.product_group_id, g.product_group
ORDER BY g.product_group_id
