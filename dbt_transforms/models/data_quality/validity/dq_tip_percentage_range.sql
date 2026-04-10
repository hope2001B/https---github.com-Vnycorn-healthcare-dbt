{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_warning']
    )
}}

-- Line patient paid percentage outside reasonable range
-- Severity: WARNING

select
    'tip_percentage_range' as check_name,
    'WARNING' as severity,
    'claim_line_item' as entity_type,
    cast(order_item_id as varchar) as entity_id,     -- fixed: was tip_id (doesn't exist)
    'out_of_range' as issue_type,
    case
        when line_patient_paid < 0
            then 'Patient paid amount is negative: ' || cast(line_patient_paid as varchar)
        when line_patient_paid > line_billed_amount
            then 'Patient paid more than billed: ' || cast(line_patient_paid as varchar)
                || ' vs billed: ' || cast(line_billed_amount as varchar)
    end
        || ' (customer_id: ' || coalesce(cast(customer_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_line_items') }}
where line_patient_paid is not null
  and line_billed_amount is not null
  and (line_patient_paid < 0 or line_patient_paid > line_billed_amount)
