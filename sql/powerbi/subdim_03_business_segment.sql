-- SUB-DIMENSION: Business Segment    key = Business Segment ID
-- Direct & proportional / Non-proportional reinsurance / Life / Life reinsurance.  Used by: dim_product
SELECT
    s.business_segment_id AS `Business Segment ID`,
    s.business_segment AS `Business Segment`
FROM (SELECT business_segment, ROW_NUMBER() OVER (ORDER BY MIN(display_order)) AS business_segment_id FROM dim_product GROUP BY business_segment) s
ORDER BY s.business_segment_id
