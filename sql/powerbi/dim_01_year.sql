-- DIMENSION: Year    key = Year
SELECT
    y.reporting_year AS `Year`,
    CONCAT('FY', y.reporting_year) AS `Year Label`,
    CASE WHEN y.reporting_year = (SELECT MAX(reporting_year) FROM dim_year) THEN 1 ELSE 0 END AS `Is Latest Year`
FROM dim_year y
ORDER BY y.reporting_year
