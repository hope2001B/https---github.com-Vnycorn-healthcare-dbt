{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_warning']
    )
}}

-- Scheduled appointments should have an estimated_duration_minutes in the future relative to created_at
-- Severity: WARNING - scheduling inconsistencies affect appointment routing

select
    'scheduled_appointment_times' as check_name,
    'WARNING' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'temporal_inconsistency' as issue_type,
    'Scheduled appointment has estimated_duration_minutes (' || cast(estimated_duration_minutes as varchar)
        || ') before or equal to created_at (' || cast(created_at as varchar) || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where is_scheduled = true
  and estimated_duration_minutes is not null
  and created_at is not null
  and estimated_duration_minutes <= extract(epoch from created_at)/60





