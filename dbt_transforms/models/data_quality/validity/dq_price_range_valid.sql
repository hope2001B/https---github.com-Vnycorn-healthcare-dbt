{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- Claim line item billed amounts should be positive
-- Severity: ERROR

select
    'price_range_valid' as check_name,
    'ERROR' as severity,
    'appointment_item' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'Item line_billed_amount is non-positive: ' || cast(line_billed_amount as varchar)
        || ' (cpt_code: ' || coalesce(cpt_code, 'N/A')            -- fixed: was item_name
        || ', customer_id: ' || coalesce(cast(customer_id as varchar), 'N/A') || ')'  -- fixed: was order_id
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_line_items') }}
where line_billed_amount is not null
  and line_billed_amount <= 0
