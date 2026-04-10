{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Detect if hospital data is stale (no updates in 7 days)
-- Severity: WARNING - hospital data changes less frequently

with freshness_check as (
    select
        max(greatest(created_at, coalesce(updated_at, created_at))) as latest_hospital_activity,
        count(*) as total_hospitals,
        current_timestamp as now
    from {{ ref('stg_hospital__hospitals') }}
)

select
    'hospitals_freshness' as check_name,
    'WARNING' as severity,
    'pipeline' as entity_type,
    'hospitals_table' as entity_id,
    'stale_data' as issue_type,
    'No hospital data updates since ' || coalesce(cast(latest_hospital_activity as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_hospital_activity)) / 86400 as integer)
        || ' days old. Total hospitals: ' || cast(total_hospitals as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_hospital_activity is null
   or latest_hospital_activity < current_timestamp - interval '7 days'





