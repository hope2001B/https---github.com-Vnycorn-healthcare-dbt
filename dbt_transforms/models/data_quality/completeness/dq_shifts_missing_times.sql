{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_error']
    )
}}

-- Shifts without scheduled start/end times cannot be properly managed
-- Severity: ERROR - scheduling data is required for workforce planning

select
    'shifts_missing_times' as check_name,
    'ERROR' as severity,
    'shift' as entity_type,
    cast(shift_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'Shift is missing time data - '
        || case when scheduled_start is null then 'scheduled_start ' else '' end
        || case when scheduled_end is null then 'scheduled_end ' else '' end
        || '(provider_id: ' || coalesce(cast(provider_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__provider_work_schedules') }}
where scheduled_start is null
   or scheduled_end is null





