{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_critical']
    )
}}

-- appointments stuck in pending status for more than 30 minutes
-- Severity: CRITICAL - stuck pending appointments mean patients are waiting

select
    'pending_appointments_stale' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'stuck_status' as issue_type,
    'appointment has been in pending status since ' || cast(created_at as varchar)
        || ' (' || cast(extract(epoch from (current_timestamp - created_at)) / 60 as integer)
        || ' minutes). patient: ' || coalesce(cast(patient_id as varchar), 'N/A')
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where status = 'pending'
  and created_at < current_timestamp - interval '30 minutes'





