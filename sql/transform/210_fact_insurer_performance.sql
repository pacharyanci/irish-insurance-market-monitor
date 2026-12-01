-- step_order: 210
-- target_table: fact_insurer_performance
-- layer: mart
-- primary_key: institution_number, reporting_year, business_type
-- description: One row per insurer, year and business type (life / non-life) from the reported S.05.01 totals, with KPIs as columns
SELECT
    k.*,
    k.net_written_premium_eur        / NULLIF(k.gross_written_premium_eur, 0) AS retention_ratio,
    k.reinsurance_premium_ceded_eur  / NULLIF(k.gross_written_premium_eur, 0) AS cession_ratio,
    k.gross_claims_incurred_eur      / NULLIF(k.gross_earned_premium_eur, 0)  AS gross_loss_ratio,
    k.net_claims_incurred_eur        / NULLIF(k.net_earned_premium_eur, 0)    AS net_loss_ratio,
    k.expenses_incurred_eur          / NULLIF(k.net_earned_premium_eur, 0)    AS expense_ratio,
    CASE WHEN k.business_type = 'Non-life'
         THEN (k.net_claims_incurred_eur + k.expenses_incurred_eur) / NULLIF(k.net_earned_premium_eur, 0)
    END                                                                       AS combined_ratio
FROM (
    SELECT
        s.institution_number,
        s.reporting_year,
        l.business_type,
        SUM(CASE WHEN m.measure_code = 'PREM_WRITTEN'    AND m.is_gross_part = 1           THEN s.value_eur END) AS gross_written_premium_eur,
        SUM(CASE WHEN m.measure_code = 'PREM_WRITTEN'    AND m.component_code = 'RI_SHARE' THEN s.value_eur END) AS reinsurance_premium_ceded_eur,
        SUM(CASE WHEN m.measure_code = 'PREM_WRITTEN'    AND m.component_code = 'NET'      THEN s.value_eur END) AS net_written_premium_eur,
        SUM(CASE WHEN m.measure_code = 'PREM_EARNED'     AND m.is_gross_part = 1           THEN s.value_eur END) AS gross_earned_premium_eur,
        SUM(CASE WHEN m.measure_code = 'PREM_EARNED'     AND m.component_code = 'NET'      THEN s.value_eur END) AS net_earned_premium_eur,
        SUM(CASE WHEN m.measure_code = 'CLAIMS_INCURRED' AND m.is_gross_part = 1           THEN s.value_eur END) AS gross_claims_incurred_eur,
        SUM(CASE WHEN m.measure_code = 'CLAIMS_INCURRED' AND m.component_code = 'RI_SHARE' THEN s.value_eur END) AS reinsurance_claims_recovered_eur,
        SUM(CASE WHEN m.measure_code = 'CLAIMS_INCURRED' AND m.component_code = 'NET'      THEN s.value_eur END) AS net_claims_incurred_eur,
        SUM(CASE WHEN m.measure_code = 'EXPENSES'                                          THEN s.value_eur END) AS expenses_incurred_eur,
        SUM(CASE WHEN m.measure_code = 'OTHER_EXPENSES'                                    THEN s.value_eur END) AS other_expenses_eur,
        SUM(CASE WHEN m.measure_code = 'TOTAL_EXPENSES'                                    THEN s.value_eur END) AS total_expenses_eur
    FROM inssource s
    JOIN dim_filing f
      ON  f.institution_number = s.institution_number
      AND f.reporting_year     = s.reporting_year
      AND f.reporting_date     = s.reporting_date
    JOIN ref_line_of_business l
      ON  l.template_code = s.template_code
      AND l.col_code      = s.col_code
      AND l.is_total      = 1
    JOIN ref_measure m
      ON  m.row_code      = s.row_code
      AND m.business_type = l.business_type
    WHERE s.base_template = 'S.05.01'
      AND s.problem IS NULL
    GROUP BY s.institution_number, s.reporting_year, l.business_type
) k
