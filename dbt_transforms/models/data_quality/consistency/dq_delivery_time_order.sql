{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_error']
    )
}}

-- encounter timestamps should follow logical appointmenting:
-- created_at <= appointment_at <= appointment_at
-- Severity: ERROR - temporal inconsistencies indicate data corruption

select
    'wait_time_appointment' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'temporal_inconsistency' as issue_type,
    case
        when appointment_at < appointment_at
            then 'Dropoff time (' || cast(appointment_at as varchar) || ') is before pickup time (' || cast(appointment_at as varchar) || ')'
        when appointment_at < created_at
            then 'Pickup time (' || cast(appointment_at as varchar) || ') is before encounter created_at (' || cast(created_at as varchar) || ')'
        when appointment_at < created_at
            then 'Dropoff time (' || cast(appointment_at as varchar) || ') is before encounter created_at (' || cast(created_at as varchar) || ')'
    end as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where (appointment_at is not null and appointment_at is not null and appointment_at < appointment_at)
   or (appointment_at is not null and created_at is not null and appointment_at < created_at)
   or (appointment_at is not null and created_at is not null and appointment_at < created_at)





