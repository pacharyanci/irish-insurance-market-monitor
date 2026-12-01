-- step_order: 110
-- target_table: fact_premium_claims_country
-- layer: fact
-- primary_key: institution_number, reporting_year, business_type, country_code, row_code
-- description: S.05.02: premiums, claims and expenses by country (home country = Ireland, plus the top 5 others). Published 2017-2022 only
SELECT
    x.institution_number,
    x.reporting_year,
    x.business_type,
    x.country_code,
    MAX(x.is_home_country)  AS is_home_country,
    x.row_code,
    x.measure_code,
    x.component_code,
    x.channel,
    x.is_gross_part,
    SUM(x.amount_eur)       AS amount_eur
FROM (
    SELECT
        s.institution_number,
        s.reporting_year,
        CASE WHEN s.template_code IN ('S.05.02.01.01', 'S.05.02.01.02') THEN 'Non-life' ELSE 'Life' END AS business_type,
        CASE WHEN s.col_name = 'Home country' THEN 'IE' ELSE s.col_code END AS country_code,
        CASE WHEN s.col_name = 'Home country' THEN 1 ELSE 0 END AS is_home_country,
        s.row_code,
        m.measure_code,
        m.component_code,
        m.channel,
        m.is_gross_part,
        s.value_eur AS amount_eur,
        ROW_NUMBER() OVER (
            PARTITION BY s.institution_number, s.reporting_year, s.template_code IN ('S.05.02.01.01', 'S.05.02.01.02'),
                         CASE WHEN s.col_name = 'Home country' THEN 'IE' ELSE s.col_code END, s.row_code
            ORDER BY CASE WHEN s.col_name = 'Home country' THEN 0 ELSE 1 END) AS pick
    FROM inssource s
    JOIN dim_filing f
      ON  f.institution_number = s.institution_number
      AND f.reporting_year     = s.reporting_year
      AND f.reporting_date     = s.reporting_date
    JOIN ref_measure m ON m.row_code = s.row_code
    WHERE s.template_code IN ('S.05.02.01.01', 'S.05.02.01.02', 'S.05.02.01.04', 'S.05.02.01.05')
      AND s.problem IS NULL
      AND (s.col_name = 'Home country' OR s.col_code IN (SELECT country_code FROM ref_country))
) x
WHERE x.pick = 1
GROUP BY x.institution_number, x.reporting_year, x.business_type, x.country_code, x.row_code,
         x.measure_code, x.component_code, x.channel, x.is_gross_part
