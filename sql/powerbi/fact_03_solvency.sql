-- FACT: Solvency  (numbers only)
-- One row per insurer and year. Amounts in EUR; ratios as fractions (1.85 = 185%).
-- Keys: Insurer ID -> dim_insurer, Year -> dim_year, SCR Band ID -> dim_scr_coverage_band
SELECT
    s.institution_number AS `Insurer ID`,
    s.reporting_year AS `Year`,
    COALESCE(s.scr_coverage_band_order, 0) AS `SCR Band ID`,
    ROUND(s.eligible_own_funds_scr_eur, 2) AS `Own Funds SCR`,
    ROUND(s.scr_eur, 2) AS `SCR`,
    ROUND(s.scr_surplus_eur, 2) AS `SCR Surplus`,
    ROUND(s.eligible_own_funds_mcr_eur, 2) AS `Own Funds MCR`,
    ROUND(s.mcr_eur, 2) AS `MCR`,
    ROUND(s.scr_coverage_ratio, 4) AS `SCR Coverage Ratio`,
    ROUND(s.mcr_coverage_ratio, 4) AS `MCR Coverage Ratio`,
    ROUND(s.total_assets_eur, 2) AS `Total Assets`,
    ROUND(s.total_liabilities_eur, 2) AS `Total Liabilities`,
    ROUND(s.excess_assets_over_liabilities_eur, 2) AS `Excess of Assets over Liabilities`
FROM fact_solvency s
