{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- Dates should not be in the far future or before a reasonable platform launch date
-- Using 2020-01-01 as the earliest valid platform date
-- Severity: ERROR - invalid dates indicate data corruption or timeservice_area issues

select
    'date_range_valid' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when created_at < '2020-01-01'::timestamp
            then 'appointment created_at is before platform launch: ' || cast(created_at as varchar)
        when created_at > current_timestamp + interval '1 day'
            then 'appointment created_at is in the future: ' || cast(created_at as varchar)
        when updated_at > current_timestamp + interval '1 day'
            then 'appointment updated_at is in the future: ' || cast(updated_at as varchar)
    end as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where (created_at is not null and created_at < '2020-01-01'::timestamp)
   or (created_at is not null and created_at > current_timestamp + interval '1 day')
   or (updated_at is not null and updated_at > current_timestamp + interval '1 day')





