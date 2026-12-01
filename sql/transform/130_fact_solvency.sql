-- step_order: 130
-- target_table: fact_solvency
-- layer: fact
-- primary_key: institution_number, reporting_year
-- description: Capital and solvency per insurer and year: own funds, SCR, MCR, coverage ratios and bands, balance sheet totals
SELECT
    k.*,
    k.eligible_own_funds_scr_eur - k.scr_eur              AS scr_surplus_eur,
    CASE WHEN k.scr_coverage_ratio IS NULL THEN 'Not reported'
         WHEN k.scr_coverage_ratio < 1.0   THEN 'Below 100%'
         WHEN k.scr_coverage_ratio < 1.3   THEN '100-130%'
         WHEN k.scr_coverage_ratio < 1.5   THEN '130-150%'
         WHEN k.scr_coverage_ratio < 2.0   THEN '150-200%'
         ELSE '200% and above' END                        AS scr_coverage_band,
    CASE WHEN k.scr_coverage_ratio IS NULL THEN 9
         WHEN k.scr_coverage_ratio < 1.0   THEN 1
         WHEN k.scr_coverage_ratio < 1.3   THEN 2
         WHEN k.scr_coverage_ratio < 1.5   THEN 3
         WHEN k.scr_coverage_ratio < 2.0   THEN 4
         ELSE 5 END                                       AS scr_coverage_band_order
FROM (
    SELECT
        s.institution_number,
        s.reporting_year,
        MAX(CASE WHEN s.template_code = 'S.23.01.01.01' AND s.col_code = 'C0010' AND s.row_code = 'R0540' THEN s.value_eur END) AS eligible_own_funds_scr_eur,
        MAX(CASE WHEN s.template_code = 'S.23.01.01.01' AND s.col_code = 'C0010' AND s.row_code = 'R0550' THEN s.value_eur END) AS eligible_own_funds_mcr_eur,
        MAX(CASE WHEN s.template_code = 'S.23.01.01.01' AND s.col_code = 'C0010' AND s.row_code = 'R0580' THEN s.value_eur END) AS scr_eur,
        MAX(CASE WHEN s.template_code = 'S.23.01.01.01' AND s.col_code = 'C0010' AND s.row_code = 'R0600' THEN s.value_eur END) AS mcr_eur,
        MAX(CASE WHEN s.template_code = 'S.23.01.01.01' AND s.col_code = 'C0010' AND s.row_code = 'R0620' THEN s.value_eur END) AS scr_coverage_ratio,
        MAX(CASE WHEN s.template_code = 'S.23.01.01.01' AND s.col_code = 'C0010' AND s.row_code = 'R0640' THEN s.value_eur END) AS mcr_coverage_ratio,
        MAX(CASE WHEN s.template_code = 'S.02.01.02'    AND s.col_code = 'C0010' AND s.row_code = 'R0500' THEN s.value_eur END) AS total_assets_eur,
        MAX(CASE WHEN s.template_code = 'S.02.01.02'    AND s.col_code = 'C0010' AND s.row_code = 'R0900' THEN s.value_eur END) AS total_liabilities_eur,
        MAX(CASE WHEN s.template_code = 'S.02.01.02'    AND s.col_code = 'C0010' AND s.row_code = 'R1000' THEN s.value_eur END) AS excess_assets_over_liabilities_eur
    FROM inssource s
    JOIN dim_filing f
      ON  f.institution_number = s.institution_number
      AND f.reporting_year     = s.reporting_year
      AND f.reporting_date     = s.reporting_date
    WHERE s.template_code IN ('S.23.01.01.01', 'S.02.01.02')
      AND s.problem IS NULL
    GROUP BY s.institution_number, s.reporting_year
) k
