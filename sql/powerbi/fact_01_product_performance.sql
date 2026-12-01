-- FACT: Product Performance  (numbers only)
-- One row per insurer, year and product. Every S.05.01 measure / component is its own column (EUR).
--   Gross = Direct + Proportional RI Accepted + Non-Proportional RI Accepted (life products report Gross only)
--   Net   = Gross - Reinsurers Share.   Empty = not reported / not applicable.
-- Keys: Insurer ID -> dim_insurer, Year -> dim_year, Product ID -> dim_product
SELECT
    f.institution_number AS `Insurer ID`,
    f.reporting_year AS `Year`,
    p.sii_lob_number AS `Product ID`,
    -- Premium Written
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_WRITTEN' AND f.component_code = 'GROSS_DIRECT' THEN f.amount_eur END), 2) AS `Premium Written - Direct`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_WRITTEN' AND f.component_code = 'GROSS_PROP_RE' THEN f.amount_eur END), 2) AS `Premium Written - Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_WRITTEN' AND f.component_code = 'GROSS_NONPROP_RE' THEN f.amount_eur END), 2) AS `Premium Written - Non-Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_WRITTEN' AND f.is_gross_part = 1 THEN f.amount_eur END), 2) AS `Premium Written - Gross`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_WRITTEN' AND f.component_code = 'RI_SHARE' THEN f.amount_eur END), 2) AS `Premium Written - Reinsurers Share`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_WRITTEN' AND f.component_code = 'NET' THEN f.amount_eur END), 2) AS `Premium Written - Net`,
    -- Premium Earned
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_EARNED' AND f.component_code = 'GROSS_DIRECT' THEN f.amount_eur END), 2) AS `Premium Earned - Direct`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_EARNED' AND f.component_code = 'GROSS_PROP_RE' THEN f.amount_eur END), 2) AS `Premium Earned - Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_EARNED' AND f.component_code = 'GROSS_NONPROP_RE' THEN f.amount_eur END), 2) AS `Premium Earned - Non-Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_EARNED' AND f.is_gross_part = 1 THEN f.amount_eur END), 2) AS `Premium Earned - Gross`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_EARNED' AND f.component_code = 'RI_SHARE' THEN f.amount_eur END), 2) AS `Premium Earned - Reinsurers Share`,
    ROUND(SUM(CASE WHEN f.measure_code = 'PREM_EARNED' AND f.component_code = 'NET' THEN f.amount_eur END), 2) AS `Premium Earned - Net`,
    -- Claims Incurred
    ROUND(SUM(CASE WHEN f.measure_code = 'CLAIMS_INCURRED' AND f.component_code = 'GROSS_DIRECT' THEN f.amount_eur END), 2) AS `Claims Incurred - Direct`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CLAIMS_INCURRED' AND f.component_code = 'GROSS_PROP_RE' THEN f.amount_eur END), 2) AS `Claims Incurred - Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CLAIMS_INCURRED' AND f.component_code = 'GROSS_NONPROP_RE' THEN f.amount_eur END), 2) AS `Claims Incurred - Non-Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CLAIMS_INCURRED' AND f.is_gross_part = 1 THEN f.amount_eur END), 2) AS `Claims Incurred - Gross`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CLAIMS_INCURRED' AND f.component_code = 'RI_SHARE' THEN f.amount_eur END), 2) AS `Claims Incurred - Reinsurers Share`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CLAIMS_INCURRED' AND f.component_code = 'NET' THEN f.amount_eur END), 2) AS `Claims Incurred - Net`,
    -- Change in Other Tech Provisions
    ROUND(SUM(CASE WHEN f.measure_code = 'CHG_OTHER_TP' AND f.component_code = 'GROSS_DIRECT' THEN f.amount_eur END), 2) AS `Change in Other Tech Provisions - Direct`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CHG_OTHER_TP' AND f.component_code = 'GROSS_PROP_RE' THEN f.amount_eur END), 2) AS `Change in Other Tech Provisions - Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CHG_OTHER_TP' AND f.component_code = 'GROSS_NONPROP_RE' THEN f.amount_eur END), 2) AS `Change in Other Tech Provisions - Non-Proportional RI Accepted`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CHG_OTHER_TP' AND f.is_gross_part = 1 THEN f.amount_eur END), 2) AS `Change in Other Tech Provisions - Gross`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CHG_OTHER_TP' AND f.component_code = 'RI_SHARE' THEN f.amount_eur END), 2) AS `Change in Other Tech Provisions - Reinsurers Share`,
    ROUND(SUM(CASE WHEN f.measure_code = 'CHG_OTHER_TP' AND f.component_code = 'NET' THEN f.amount_eur END), 2) AS `Change in Other Tech Provisions - Net`,
    -- Expenses
    ROUND(SUM(CASE WHEN f.measure_code = 'EXPENSES' THEN f.amount_eur END), 2) AS `Expenses Incurred`
FROM fact_premium_claims f
JOIN dim_product p ON p.lob_code = f.lob_code
GROUP BY f.institution_number, f.reporting_year, p.sii_lob_number
