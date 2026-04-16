{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Shifts that were not properly closed (no actual_end after scheduled_end has passed)
-- Severity: WARNING - unclosed shifts affect workforce analytics

select
    'incomplete_shifts_stale' as check_name,
    'WARNING' as severity,
    'shift' as entity_type,
    cast(shift_id as varchar) as entity_id,
    'stuck_status' as issue_type,
    'Shift scheduled to end at ' || cast(scheduled_end as varchar)
        || ' but has no actual_end recorded. '
        || cast(extract(epoch from (current_timestamp - scheduled_end)) / 3600 as integer)
        || ' hours overdue. provider: ' || coalesce(cast(provider_id as varchar), 'N/A')
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__provider_work_schedules') }}
where actual_end is null
  and scheduled_end is not null
  and scheduled_end < current_timestamp - interval '2 hours'
  and status not in ('cancelled', 'completed')





