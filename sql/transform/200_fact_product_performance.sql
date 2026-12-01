-- step_order: 200
-- target_table: fact_product_performance
-- layer: mart
-- primary_key: institution_number, reporting_year, lob_code
-- description: One row per insurer, year and product with premium, claims, reinsurance and expense KPIs as columns (ratios: 1.00 = 100%)
SELECT
    k.*,
    k.net_written_premium_eur        / NULLIF(k.gross_written_premium_eur, 0) AS retention_ratio,
    k.reinsurance_premium_ceded_eur  / NULLIF(k.gross_written_premium_eur, 0) AS cession_ratio,
    k.gross_claims_incurred_eur      / NULLIF(k.gross_earned_premium_eur, 0)  AS gross_loss_ratio,
    k.net_claims_incurred_eur        / NULLIF(k.net_earned_premium_eur, 0)    AS net_loss_ratio,
    k.expenses_incurred_eur          / NULLIF(k.net_earned_premium_eur, 0)    AS expense_ratio,
    CASE WHEN k.business_type = 'Non-life'
         THEN (k.net_claims_incurred_eur + k.expenses_incurred_eur) / NULLIF(k.net_earned_premium_eur, 0)
    END                                                                       AS combined_ratio,
    k.reinsurance_claims_recovered_eur / NULLIF(k.gross_claims_incurred_eur, 0) AS reinsurance_recovery_ratio
FROM (
    SELECT
        p.institution_number,
        p.reporting_year,
        p.lob_code,
        d.business_type,
        SUM(CASE WHEN p.measure_code = 'PREM_WRITTEN' AND p.component_code IN ('GROSS_DIRECT', 'GROSS') THEN p.amount_eur END)       AS gwp_direct_eur,
        SUM(CASE WHEN p.measure_code = 'PREM_WRITTEN' AND p.component_code IN ('GROSS_PROP_RE', 'GROSS_NONPROP_RE') THEN p.amount_eur END) AS gwp_reinsurance_accepted_eur,
        SUM(CASE WHEN p.measure_code = 'PREM_WRITTEN'    AND p.is_gross_part = 1           THEN p.amount_eur END) AS gross_written_premium_eur,
        SUM(CASE WHEN p.measure_code = 'PREM_WRITTEN'    AND p.component_code = 'RI_SHARE' THEN p.amount_eur END) AS reinsurance_premium_ceded_eur,
        SUM(CASE WHEN p.measure_code = 'PREM_WRITTEN'    AND p.component_code = 'NET'      THEN p.amount_eur END) AS net_written_premium_eur,
        SUM(CASE WHEN p.measure_code = 'PREM_EARNED'     AND p.is_gross_part = 1           THEN p.amount_eur END) AS gross_earned_premium_eur,
        SUM(CASE WHEN p.measure_code = 'PREM_EARNED'     AND p.component_code = 'NET'      THEN p.amount_eur END) AS net_earned_premium_eur,
        SUM(CASE WHEN p.measure_code = 'CLAIMS_INCURRED' AND p.is_gross_part = 1           THEN p.amount_eur END) AS gross_claims_incurred_eur,
        SUM(CASE WHEN p.measure_code = 'CLAIMS_INCURRED' AND p.component_code = 'RI_SHARE' THEN p.amount_eur END) AS reinsurance_claims_recovered_eur,
        SUM(CASE WHEN p.measure_code = 'CLAIMS_INCURRED' AND p.component_code = 'NET'      THEN p.amount_eur END) AS net_claims_incurred_eur,
        SUM(CASE WHEN p.measure_code = 'EXPENSES'                                          THEN p.amount_eur END) AS expenses_incurred_eur
    FROM fact_premium_claims p
    JOIN dim_product d ON d.lob_code = p.lob_code
    GROUP BY p.institution_number, p.reporting_year, p.lob_code, d.business_type
) k
