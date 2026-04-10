{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_critical']
    )
}}

-- Detect if appointments data is stale (no new appointments in the last 2 hours)
-- For a food encounter platform, appointments should flow continuously
-- Severity: CRITICAL - stale appointment data likely indicates pipeline failure

with freshness_check as (
    select
        max(created_at) as latest_appointment_at,
        count(*) as total_appointments,
        current_timestamp as now
    from {{ ref('stg_appointments__appointments') }}
)

select
    'appointments_freshness' as check_name,
    'CRITICAL' as severity,
    'pipeline' as entity_type,
    'appointments_table' as entity_id,
    'stale_data' as issue_type,
    'No new appointments since ' || coalesce(cast(latest_appointment_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_appointment_at)) / 3600 as integer)
        || ' hours old. Total appointments: ' || cast(total_appointments as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_appointment_at is null
   or latest_appointment_at < current_timestamp - interval '2 hours'





