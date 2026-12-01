-- FACT: Premium by Country  (numbers only)
-- One row per insurer, year, business type and country (EUR). CBI published this for 2017-2022 only:
-- each insurer's home country (Ireland) plus its top 5 other countries.
-- Keys: Insurer ID -> dim_insurer, Year -> dim_year, Business Type ID -> subdim_business_type, Country ID -> dim_country
SELECT
    c.institution_number AS `Insurer ID`,
    c.reporting_year AS `Year`,
    CASE WHEN c.business_type = 'Non-life' THEN 1 WHEN c.business_type = 'Life' THEN 2 END AS `Business Type ID`,
    k.country_id AS `Country ID`,
    ROUND(SUM(CASE WHEN c.measure_code = 'PREM_WRITTEN' AND c.is_gross_part = 1 THEN c.amount_eur END), 2) AS `Premium Written - Gross`,
    ROUND(SUM(CASE WHEN c.measure_code = 'PREM_WRITTEN' AND c.component_code = 'RI_SHARE' THEN c.amount_eur END), 2) AS `Premium Written - Reinsurers Share`,
    ROUND(SUM(CASE WHEN c.measure_code = 'PREM_WRITTEN' AND c.component_code = 'NET' THEN c.amount_eur END), 2) AS `Premium Written - Net`,
    ROUND(SUM(CASE WHEN c.measure_code = 'PREM_EARNED' AND c.component_code = 'NET' THEN c.amount_eur END), 2) AS `Premium Earned - Net`,
    ROUND(SUM(CASE WHEN c.measure_code = 'CLAIMS_INCURRED' AND c.is_gross_part = 1 THEN c.amount_eur END), 2) AS `Claims Incurred - Gross`,
    ROUND(SUM(CASE WHEN c.measure_code = 'CLAIMS_INCURRED' AND c.component_code = 'NET' THEN c.amount_eur END), 2) AS `Claims Incurred - Net`,
    ROUND(SUM(CASE WHEN c.measure_code = 'EXPENSES' THEN c.amount_eur END), 2) AS `Expenses Incurred`
FROM fact_premium_claims_country c
JOIN (SELECT country_code, ROW_NUMBER() OVER (ORDER BY country_code) AS country_id FROM dim_country) k ON k.country_code = c.country_code
GROUP BY c.institution_number, c.reporting_year, c.business_type, k.country_id
