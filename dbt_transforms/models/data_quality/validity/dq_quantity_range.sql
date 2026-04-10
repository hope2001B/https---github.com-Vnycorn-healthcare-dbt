{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- Claim line item units_of_service should be between 1 and 100
-- Severity: ERROR

select
    'quantity_range' as check_name,
    'ERROR' as severity,
    'appointment_item' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'Item units_of_service is out of valid range (1-100): ' || cast(units_of_service as varchar)
        || ' (cpt_code: ' || coalesce(cpt_code, 'N/A')             -- fixed: was item_name
        || ', customer_id: ' || coalesce(cast(customer_id as varchar), 'N/A') || ')'  -- fixed: was order_id
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_line_items') }}
where units_of_service is not null
  and (units_of_service <= 0 or units_of_service > 100)
