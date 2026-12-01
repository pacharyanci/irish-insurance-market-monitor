-- step_order: 60
-- target_table: dim_country
-- layer: dimension
-- primary_key: country_code
-- description: ISO countries with EU / EEA / UK flags; used_in_data = appears in the S.05.02 country split
SELECT
    c.country_code,
    c.country_name,
    c.is_ireland,
    c.is_eu,
    c.is_eea,
    c.is_uk,
    CASE WHEN u.country_code IS NULL THEN 0 ELSE 1 END AS used_in_data
FROM ref_country c
LEFT JOIN (SELECT DISTINCT CASE WHEN col_name = 'Home country' THEN 'IE' ELSE col_code END AS country_code
           FROM inssource
           WHERE base_template = 'S.05.02' AND problem IS NULL) u
  ON u.country_code = c.country_code
