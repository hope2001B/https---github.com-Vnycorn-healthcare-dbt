{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_error']
    )
}}

-- Duplicate line items per customer indicate processing errors
-- Severity: ERROR

with duplicates as (
    select
        customer_id,                                    -- fixed: was order_id (doesn't exist in claim_line_items)
        count(*) as duplicate_count,
        sum(line_patient_paid) as total_copay_amount,   -- fixed: was tip_id/cast(null) 
        string_agg(cast(order_item_id as varchar), ', ') as item_ids  -- fixed: was tip_id
    from {{ ref('stg_claims__claim_line_items') }}
    where customer_id is not null
    group by customer_id
    having count(*) > 1
)

select
    'duplicate_tips' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(customer_id as varchar) as entity_id,
    'duplicate_per_appointment' as issue_type,
    'customer has ' || cast(duplicate_count as varchar) || ' claim line records totaling '
        || coalesce(cast(total_copay_amount as varchar), 'N/A')
        || ' (item_ids: ' || item_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
