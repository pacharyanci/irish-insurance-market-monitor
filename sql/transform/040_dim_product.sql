-- step_order: 40
-- target_table: dim_product
-- layer: dimension
-- primary_key: lob_code
-- description: Product hierarchy: business type > product group > product line, mapped to the official Solvency II line of business
SELECT
    lob_code,
    business_type,
    product_group,
    product_line,
    sii_lob_number,
    sii_lob_name,
    business_segment,
    display_order
FROM ref_line_of_business
WHERE is_total = 0
