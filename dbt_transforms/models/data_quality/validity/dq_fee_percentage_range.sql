{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_warning']
    )
}}

-- encounter and service fees should not exceed 50% of the appointment adjustment_amount
-- Severity: WARNING - unusually high fees may be intentional for small appointments

select
    'fee_percentage_range' as check_name,
    'WARNING' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when total_amount > adjustment_amount * 0.5
            then 'encounter fee (' || cast(total_amount as varchar)
                || ') exceeds 50% of adjustment_amount (' || cast(adjustment_amount as varchar)
                || '). Fee ratio: ' || cast(round(total_amount / nullif(adjustment_amount, 0) * 100, 1) as varchar) || '%'
        when cast(null as numeric) > adjustment_amount * 0.5
            then 'Service fee (' || cast(cast(null as numeric) as varchar)
                || ') exceeds 50% of adjustment_amount (' || cast(adjustment_amount as varchar)
                || '). Fee ratio: ' || cast(round(cast(null as numeric) / nullif(adjustment_amount, 0) * 100, 1) as varchar) || '%'
    end as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where adjustment_amount is not null
  and adjustment_amount > 0
  and (
      (total_amount is not null and total_amount > adjustment_amount * 0.5)
      or (cast(null as numeric) is not null and cast(null as numeric) > adjustment_amount * 0.5)
  )





