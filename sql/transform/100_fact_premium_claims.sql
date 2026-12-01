-- step_order: 100
-- target_table: fact_premium_claims
-- layer: fact
-- primary_key: institution_number, reporting_year, lob_code, row_code
-- description: S.05.01 in long format: every premium, claim and expense figure by insurer, year, product and measure
SELECT
    s.institution_number,
    s.reporting_year,
    l.lob_code,
    s.row_code,
    m.measure_code,
    m.component_code,
    m.channel,
    m.is_gross_part,
    s.value_eur AS amount_eur
FROM inssource s
JOIN dim_filing f
  ON  f.institution_number = s.institution_number
  AND f.reporting_year     = s.reporting_year
  AND f.reporting_date     = s.reporting_date
JOIN ref_line_of_business l
  ON  l.template_code = s.template_code
  AND l.col_code      = s.col_code
  AND l.is_total      = 0
JOIN ref_measure m
  ON  m.row_code      = s.row_code
  AND m.business_type = l.business_type
WHERE s.base_template = 'S.05.01'
  AND s.problem IS NULL
