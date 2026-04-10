{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Detect if shift data is stale (no new shifts in 24 hours)
-- Severity: WARNING - shifts should be scheduled daily

with freshness_check as (
    select
        max(created_at) as latest_shift_at,
        count(*) as total_shifts,
        current_timestamp as now
    from {{ ref('stg_provider__provider_work_schedules') }}
)

select
    'shifts_freshness' as check_name,
    'WARNING' as severity,
    'pipeline' as entity_type,
    'shifts_table' as entity_id,
    'stale_data' as issue_type,
    'No new shifts since ' || coalesce(cast(latest_shift_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_shift_at)) / 3600 as integer)
        || ' hours old. Total shifts: ' || cast(total_shifts as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_shift_at is null
   or latest_shift_at < current_timestamp - interval '24 hours'





