{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_warning']
    )
}}

-- Shift duration should be between 30 minutes and 24 hours
-- Severity: WARNING - extreme shift durations indicate scheduling or clock-out issues

select
    'shift_duration_range' as check_name,
    'WARNING' as severity,
    'shift' as entity_type,
    cast(shift_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when extract(epoch from (scheduled_end - scheduled_start)) / 60 < 30
            then 'Scheduled shift is under 30 minutes: '
                || cast(round(extract(epoch from (scheduled_end - scheduled_start)) / 60, 1) as varchar)
                || ' minutes'
        when extract(epoch from (scheduled_end - scheduled_start)) / 3600 > 24
            then 'Scheduled shift exceeds 24 hours: '
                || cast(round(extract(epoch from (scheduled_end - scheduled_start)) / 3600, 1) as varchar)
                || ' hours'
        when actual_start is not null and actual_end is not null
            and extract(epoch from (actual_end - actual_start)) / 3600 > 24
            then 'Actual shift exceeds 24 hours: '
                || cast(round(extract(epoch from (actual_end - actual_start)) / 3600, 1) as varchar)
                || ' hours'
    end
        || ' (provider_id: ' || coalesce(cast(provider_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__provider_work_schedules') }}
where (scheduled_start is not null and scheduled_end is not null
       and (extract(epoch from (scheduled_end - scheduled_start)) / 60 < 30
            or extract(epoch from (scheduled_end - scheduled_start)) / 3600 > 24))
   or (actual_start is not null and actual_end is not null
       and extract(epoch from (actual_end - actual_start)) / 3600 > 24)





