-- step_order: 220
-- target_table: fact_market_product
-- layer: mart
-- primary_key: reporting_year, lob_code
-- description: Market view per year and product: number of insurers writing it, totals, Irish-market share, concentration (HHI) and KPIs
SELECT
    t.*,
    t.gross_written_premium_eur / NULLIF(SUM(t.gross_written_premium_eur)
        OVER (PARTITION BY t.reporting_year, t.business_type), 0)            AS share_of_business_type_gwp,
    t.reinsurance_premium_ceded_eur / NULLIF(t.gross_written_premium_eur, 0) AS cession_ratio,
    t.net_claims_incurred_eur / NULLIF(t.net_earned_premium_eur, 0)          AS net_loss_ratio,
    t.expenses_incurred_eur / NULLIF(t.net_earned_premium_eur, 0)            AS expense_ratio,
    CASE WHEN t.business_type = 'Non-life'
         THEN (t.net_claims_incurred_eur + t.expenses_incurred_eur) / NULLIF(t.net_earned_premium_eur, 0)
    END                                                                      AS combined_ratio
FROM (
    SELECT
        q.reporting_year,
        q.lob_code,
        q.business_type,
        SUM(CASE WHEN q.gross_written_premium_eur > 0 THEN 1 ELSE 0 END)                       AS insurers_writing,
        SUM(CASE WHEN q.gross_written_premium_eur > 0 AND i.is_irish_market = 1 THEN 1 ELSE 0 END) AS irish_market_insurers_writing,
        SUM(q.gross_written_premium_eur)                                                       AS gross_written_premium_eur,
        SUM(CASE WHEN i.is_irish_market = 1 THEN q.gross_written_premium_eur END)              AS irish_market_gwp_eur,
        SUM(q.reinsurance_premium_ceded_eur)                                                   AS reinsurance_premium_ceded_eur,
        SUM(q.net_written_premium_eur)                                                         AS net_written_premium_eur,
        SUM(q.net_earned_premium_eur)                                                          AS net_earned_premium_eur,
        SUM(q.gross_claims_incurred_eur)                                                       AS gross_claims_incurred_eur,
        SUM(q.net_claims_incurred_eur)                                                         AS net_claims_incurred_eur,
        SUM(q.expenses_incurred_eur)                                                           AS expenses_incurred_eur,
        MAX(q.gross_written_premium_eur) / NULLIF(SUM(CASE WHEN q.gross_written_premium_eur > 0
                                                           THEN q.gross_written_premium_eur END), 0) AS largest_insurer_share,
        10000 * SUM(CASE WHEN q.gross_written_premium_eur > 0
                         THEN POWER(q.gross_written_premium_eur / q.positive_market_gwp, 2) END) AS hhi_concentration
    FROM (
        SELECT pp.*,
               SUM(CASE WHEN pp.gross_written_premium_eur > 0 THEN pp.gross_written_premium_eur END)
                   OVER (PARTITION BY pp.reporting_year, pp.lob_code) AS positive_market_gwp
        FROM fact_product_performance pp
    ) q
    JOIN dim_insurer i ON i.institution_number = q.institution_number
    GROUP BY q.reporting_year, q.lob_code, q.business_type
) t
