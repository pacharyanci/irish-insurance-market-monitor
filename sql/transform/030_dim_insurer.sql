-- step_order: 30
-- target_table: dim_insurer
-- layer: dimension
-- primary_key: institution_number
-- description: One row per insurer: latest name, CBI type, brand group, market segment, years active
SELECT
    l.institution_number,
    l.lei,
    l.institution_name                                  AS insurer_name,
    n.former_names,
    CASE l.type_code WHEN 'LIFE' THEN 'Life'
                     WHEN 'NONLIFE' THEN 'Non-life'
                     WHEN 'REINS' THEN 'Reinsurance' END AS cbi_type,
    COALESCE(seg.brand_group, l.institution_name)       AS brand_group,
    COALESCE(seg.market_segment,
             CASE l.type_code WHEN 'LIFE' THEN 'Cross-border life'
                              WHEN 'NONLIFE' THEN 'Cross-border non-life, specialty & captive'
                              ELSE 'Reinsurer (incl. captive reinsurers)' END) AS market_segment,
    CASE WHEN seg.market_segment IS NULL THEN 0 ELSE 1 END AS is_irish_market,
    y.first_year,
    y.last_year,
    CASE WHEN y.last_year = (SELECT MAX(reporting_year) FROM inssource)
         THEN 'Active' ELSE 'No longer filing' END      AS status,
    seg.note
FROM (
    SELECT d.*,
           ROW_NUMBER() OVER (PARTITION BY d.institution_number ORDER BY d.reporting_date DESC) AS rn
    FROM (SELECT DISTINCT institution_number, lei, institution_name, type_code, reporting_date
          FROM inssource WHERE problem IS NULL) d
) l
JOIN (SELECT institution_number, MIN(reporting_year) AS first_year, MAX(reporting_year) AS last_year
      FROM inssource WHERE problem IS NULL
      GROUP BY institution_number) y
  ON y.institution_number = l.institution_number
LEFT JOIN (SELECT a.institution_number,
                  GROUP_CONCAT(DISTINCT a.institution_name ORDER BY a.institution_name SEPARATOR ' | ') AS former_names
           FROM (SELECT DISTINCT institution_number, institution_name, reporting_date
                 FROM inssource WHERE problem IS NULL) a
           JOIN (SELECT institution_number, institution_name
                 FROM (SELECT institution_number, institution_name,
                              ROW_NUMBER() OVER (PARTITION BY institution_number ORDER BY reporting_date DESC) AS rn
                       FROM (SELECT DISTINCT institution_number, institution_name, reporting_date
                             FROM inssource WHERE problem IS NULL) dn) z
                 WHERE z.rn = 1) cur
             ON cur.institution_number = a.institution_number
            AND cur.institution_name  <> a.institution_name
           GROUP BY a.institution_number) n
  ON n.institution_number = l.institution_number
LEFT JOIN ref_insurer_segment seg
  ON seg.institution_number = l.institution_number
WHERE l.rn = 1
