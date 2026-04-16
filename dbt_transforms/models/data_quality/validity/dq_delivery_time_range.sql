{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- encounter durations outside a reasonable range
-- Under 2 minutes or over 4 hours is suspicious for food encounter
-- Severity: ERROR - impossible durations indicate timing data errors

select
    'wait_time_range' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when actual_duration_minutes < 2
            then 'encounter duration impossibly short: ' || cast(actual_duration_minutes as varchar) || ' minutes'
        when actual_duration_minutes > 240
            then 'encounter duration exceeds 4 hours: ' || cast(actual_duration_minutes as varchar) || ' minutes'
        when estimated_duration_minutes < 2
            then 'Estimated duration impossibly short: ' || cast(estimated_duration_minutes as varchar) || ' minutes'
        when estimated_duration_minutes > 240
            then 'Estimated duration exceeds 4 hours: ' || cast(estimated_duration_minutes as varchar) || ' minutes'
    end as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where (actual_duration_minutes is not null and (actual_duration_minutes < 2 or actual_duration_minutes > 240))
   or (estimated_duration_minutes is not null and (estimated_duration_minutes < 2 or estimated_duration_minutes > 240))





