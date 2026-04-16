{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- appointment amounts outside a reasonable range for food encounter
-- Severity: ERROR - extreme amounts indicate data errors or fraud

select
    'appointment_amount_range' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when total_amount <= 0 then 'appointment total_amount is non-positive: ' || cast(total_amount as varchar)
        when total_amount > 5000 then 'appointment total_amount exceeds $5,000: ' || cast(total_amount as varchar)
        when adjustment_amount <= 0 then 'appointment adjustment_amount is non-positive: ' || cast(adjustment_amount as varchar)
        when adjustment_amount > 5000 then 'appointment adjustment_amount exceeds $5,000: ' || cast(adjustment_amount as varchar)
    end as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where (total_amount is not null and (total_amount <= 0 or total_amount > 5000))
   or (adjustment_amount is not null and (adjustment_amount <= 0 or adjustment_amount > 5000))





