-- FACT: Insurer Performance  (numbers only)
-- One row per insurer, year and business type, from the totals each insurer reported (EUR).
-- Keys: Insurer ID -> dim_insurer, Year -> dim_year, Business Type ID -> subdim_business_type
SELECT
    f.institution_number AS `Insurer ID`,
    f.reporting_year AS `Year`,
    CASE WHEN f.business_type = 'Non-life' THEN 1 WHEN f.business_type = 'Life' THEN 2 END AS `Business Type ID`,
    ROUND(f.gross_written_premium_eur, 2) AS `Premium Written - Gross`,
    ROUND(f.reinsurance_premium_ceded_eur, 2) AS `Premium Written - Reinsurers Share`,
    ROUND(f.net_written_premium_eur, 2) AS `Premium Written - Net`,
    ROUND(f.gross_earned_premium_eur, 2) AS `Premium Earned - Gross`,
    ROUND(f.net_earned_premium_eur, 2) AS `Premium Earned - Net`,
    ROUND(f.gross_claims_incurred_eur, 2) AS `Claims Incurred - Gross`,
    ROUND(f.reinsurance_claims_recovered_eur, 2) AS `Claims Incurred - Reinsurers Share`,
    ROUND(f.net_claims_incurred_eur, 2) AS `Claims Incurred - Net`,
    ROUND(f.expenses_incurred_eur, 2) AS `Expenses Incurred`,
    ROUND(f.other_expenses_eur, 2) AS `Other Expenses`,
    ROUND(f.total_expenses_eur, 2) AS `Total Expenses`
FROM fact_insurer_performance f
