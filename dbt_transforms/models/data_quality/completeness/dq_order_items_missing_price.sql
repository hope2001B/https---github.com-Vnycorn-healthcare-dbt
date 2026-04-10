{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_critical']
    )
}}

-- Claim line items without pricing data break financial calculations
-- Severity: CRITICAL

select
    'appointment_items_missing_price' as check_name,
    'CRITICAL' as severity,
    'appointment_item' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'Claim line item is missing pricing - '
        || case when line_billed_amount is null then 'line_billed_amount ' else '' end
        || case when line_patient_paid  is null then 'line_patient_paid '  else '' end
        || '(customer_id: ' || coalesce(cast(customer_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_line_items') }}
where line_billed_amount is null
   or line_patient_paid is null                     -- fixed: was total_price (doesn't exist)
