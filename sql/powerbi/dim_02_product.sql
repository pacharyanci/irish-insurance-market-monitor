-- DIMENSION: Product    key = Product ID   (Product ID = official Solvency II line-of-business number)
-- Links to: subdim_product_group (Product Group ID), subdim_business_segment (Business Segment ID)
SELECT
    p.sii_lob_number AS `Product ID`,
    p.product_line AS `Product Line`,
    p.sii_lob_name AS `SII Line of Business`,
    g.product_group_id AS `Product Group ID`,
    s.business_segment_id AS `Business Segment ID`,
    p.display_order AS `Product Sort`
FROM dim_product p
JOIN (SELECT product_group, ROW_NUMBER() OVER (ORDER BY MIN(display_order)) AS product_group_id FROM dim_product GROUP BY product_group) g ON g.product_group = p.product_group
JOIN (SELECT business_segment, ROW_NUMBER() OVER (ORDER BY MIN(display_order)) AS business_segment_id FROM dim_product GROUP BY business_segment) s ON s.business_segment = p.business_segment
ORDER BY p.display_order
