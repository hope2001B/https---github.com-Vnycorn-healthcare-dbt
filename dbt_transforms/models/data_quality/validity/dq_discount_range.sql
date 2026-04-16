{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- Discount amount should not exceed the appointment adjustment_amount
-- Severity: ERROR - over-discounting causes negative appointment values

select
    'discount_range' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when discount_amount < 0
            then 'appointment has negative discount_amount: ' || cast(discount_amount as varchar)
        when discount_amount > adjustment_amount
            then 'appointment discount (' || cast(discount_amount as varchar)
                || ') exceeds adjustment_amount (' || cast(adjustment_amount as varchar) || ')'
    end as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where discount_amount is not null
  and adjustment_amount is not null
  and (discount_amount < 0 or discount_amount > adjustment_amount)





