-- FACT: Market Product  (numbers only)
-- One row per year and product: market size, number of insurers, concentration (HHI 0-10,000).
-- Keys: Year -> dim_year, Product ID -> dim_product, Concentration ID -> dim_concentration
SELECT
    m.reporting_year AS `Year`,
    p.sii_lob_number AS `Product ID`,
    CASE WHEN m.hhi_concentration IS NULL THEN 0 WHEN m.hhi_concentration < 1500 THEN 1 WHEN m.hhi_concentration <= 2500 THEN 2 ELSE 3 END AS `Concentration ID`,
    m.insurers_writing AS `Insurers Writing`,
    m.irish_market_insurers_writing AS `Irish Market Insurers Writing`,
    ROUND(m.gross_written_premium_eur, 2) AS `Premium Written - Gross`,
    ROUND(m.irish_market_gwp_eur, 2) AS `Irish Market Insurers Premium Written - Gross`,
    ROUND(m.reinsurance_premium_ceded_eur, 2) AS `Premium Written - Reinsurers Share`,
    ROUND(m.net_written_premium_eur, 2) AS `Premium Written - Net`,
    ROUND(m.net_earned_premium_eur, 2) AS `Premium Earned - Net`,
    ROUND(m.gross_claims_incurred_eur, 2) AS `Claims Incurred - Gross`,
    ROUND(m.net_claims_incurred_eur, 2) AS `Claims Incurred - Net`,
    ROUND(m.expenses_incurred_eur, 2) AS `Expenses Incurred`,
    ROUND(m.largest_insurer_share, 4) AS `Largest Insurer Share`,
    ROUND(m.hhi_concentration, 0) AS `HHI`
FROM fact_market_product m
JOIN dim_product p ON p.lob_code = m.lob_code
