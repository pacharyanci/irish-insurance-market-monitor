-- step_order: 50
-- target_table: dim_measure
-- layer: dimension
-- primary_key: row_code
-- description: What each S.05.01 / S.05.02 row means: measure (premiums, claims...) x component (gross direct, ceded, net...)
SELECT
    row_code,
    business_type,
    measure_code,
    measure_name,
    component_code,
    component_name,
    channel,
    is_gross_part,
    measure_order,
    component_order
FROM ref_measure
