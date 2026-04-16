{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_critical']
    )
}}

-- encounters stuck in pending or assigned status for more than 45 minutes
-- Severity: CRITICAL - stuck encounters mean food is getting cold

select
    'pending_encounters_stale' as check_name,
    'CRITICAL' as severity,
    'encounter' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'stuck_status' as issue_type,
    'encounter has been in "' || status || '" status since ' || cast(created_at as varchar)
        || ' (' || cast(extract(epoch from (current_timestamp - created_at)) / 60 as integer)
        || ' minutes). appointment: ' || coalesce(cast(appointment_id as varchar), 'N/A')
        || ', provider: ' || coalesce(cast(provider_id as varchar), 'N/A')
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where status in ('pending', 'assigned')
  and created_at < current_timestamp - interval '45 minutes'





