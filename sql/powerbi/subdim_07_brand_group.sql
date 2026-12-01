-- SUB-DIMENSION: Brand Group    key = Brand Group ID   (joins sister companies, e.g. Zurich life + non-life)
-- Used by: dim_insurer
SELECT
    g.brand_group_id AS `Brand Group ID`,
    g.brand_group AS `Brand Group`
FROM (SELECT brand_group, ROW_NUMBER() OVER (ORDER BY brand_group) AS brand_group_id FROM dim_insurer GROUP BY brand_group) g
ORDER BY g.brand_group_id
