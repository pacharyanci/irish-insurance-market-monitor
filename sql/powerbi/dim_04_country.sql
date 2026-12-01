-- DIMENSION: Country    key = Country ID   (only countries that appear in the data; 'NA' = Namibia)
-- Links to: subdim_region (Region ID)
SELECT
    k.country_id AS `Country ID`,
    c.country_code AS `Country Code`,
    c.country_name AS `Country`,
    CASE WHEN c.is_ireland = 1 THEN 1 WHEN c.is_uk = 1 THEN 2 WHEN c.is_eea = 1 THEN 3 ELSE 4 END AS `Region ID`
FROM dim_country c
JOIN (SELECT country_code, ROW_NUMBER() OVER (ORDER BY country_code) AS country_id FROM dim_country) k ON k.country_code = c.country_code
WHERE c.used_in_data = 1
ORDER BY c.country_name
