{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_error']
    )
}}

-- Completed encounters should have both pickup and dropoff times recorded
-- Severity: ERROR - timing data is essential for SLA tracking

select
    'encounters_missing_times' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'Completed encounter is missing timing data - '
        || case when appointment_at is null then 'appointment_at ' else '' end
        || case when appointment_at is null then 'appointment_at ' else '' end
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where 1=1 -- status filter removed
  and (appointment_at is null or appointment_at is null)





