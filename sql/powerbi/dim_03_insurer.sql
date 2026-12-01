-- DIMENSION: Insurer    key = Insurer ID   (Insurer ID = CBI institution number)
-- Links to: subdim_brand_group, subdim_licence_type, subdim_market_segment, subdim_market_focus, subdim_status
SELECT
    i.institution_number AS `Insurer ID`,
    i.insurer_name AS `Insurer`,
    i.lei AS `LEI`,
    i.former_names AS `Former Names`,
    i.first_year AS `First Year Filed`,
    i.last_year AS `Last Year Filed`,
    g.brand_group_id AS `Brand Group ID`,
    CASE i.cbi_type WHEN 'Non-life' THEN 1 WHEN 'Life' THEN 2 WHEN 'Reinsurance' THEN 3 END AS `Licence Type ID`,
    s.market_segment_id AS `Market Segment ID`,
    CASE WHEN i.is_irish_market = 1 THEN 1 ELSE 2 END AS `Market Focus ID`,
    CASE WHEN i.status = 'Active' THEN 1 ELSE 2 END AS `Status ID`
FROM dim_insurer i
JOIN (SELECT brand_group, ROW_NUMBER() OVER (ORDER BY brand_group) AS brand_group_id FROM dim_insurer GROUP BY brand_group) g ON g.brand_group = i.brand_group
JOIN (SELECT market_segment, ROW_NUMBER() OVER (ORDER BY MAX(is_irish_market) DESC, MIN(cbi_type) DESC, market_segment) AS market_segment_id FROM dim_insurer GROUP BY market_segment) s ON s.market_segment = i.market_segment
ORDER BY i.insurer_name
