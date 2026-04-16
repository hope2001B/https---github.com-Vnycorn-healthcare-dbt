{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_error']
    )
}}

-- A provider should not have overlapping shifts
-- Severity: ERROR - overlapping shifts indicate scheduling errors

select
    'shift_time_overlap' as check_name,
    'ERROR' as severity,
    'shift' as entity_type,
    cast(s1.shift_id as varchar) as entity_id,
    'temporal_overlap' as issue_type,
    'Shift overlaps with shift_id ' || cast(s2.shift_id as varchar)
        || ' for provider_id ' || cast(s1.provider_id as varchar)
        || '. Shift 1: ' || cast(s1.scheduled_start as varchar) || ' - ' || cast(s1.scheduled_end as varchar)
        || ', Shift 2: ' || cast(s2.scheduled_start as varchar) || ' - ' || cast(s2.scheduled_end as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__provider_work_schedules') }} s1
inner join {{ ref('stg_provider__provider_work_schedules') }} s2
    on s1.provider_id = s2.provider_id
    and s1.shift_id < s2.shift_id
    and s1.scheduled_start < s2.scheduled_end
    and s1.scheduled_end > s2.scheduled_start
where s1.status not in ('cancelled')
  and s2.status not in ('cancelled')
  and s1.scheduled_start is not null
  and s1.scheduled_end is not null
  and s2.scheduled_start is not null
  and s2.scheduled_end is not null





