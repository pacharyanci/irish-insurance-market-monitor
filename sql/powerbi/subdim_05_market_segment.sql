-- SUB-DIMENSION: Market Segment    key = Market Segment ID
-- Irish market (non-life / health / life) vs cross-border and reinsurers.  Used by: dim_insurer
SELECT
    s.market_segment_id AS `Market Segment ID`,
    s.market_segment AS `Market Segment`,
    CASE WHEN s.market_segment LIKE 'Irish market%' THEN 1 ELSE 2 END AS `Market Focus ID`
FROM (SELECT market_segment, ROW_NUMBER() OVER (ORDER BY MAX(is_irish_market) DESC, MIN(cbi_type) DESC, market_segment) AS market_segment_id FROM dim_insurer GROUP BY market_segment) s
ORDER BY s.market_segment_id
