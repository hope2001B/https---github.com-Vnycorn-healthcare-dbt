{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_critical']
    )
}}

-- Detect if encounters data is stale (no new encounters in the last 2 hours)
-- Severity: CRITICAL - stale encounter data indicates pipeline or operational failure

with freshness_check as (
    select
        max(created_at) as latest_encounter_at,
        count(*) as total_orders,
        current_timestamp as now
    from {{ ref('stg_appointments__appointments') }}
)

select
    'encounters_freshness' as check_name,
    'CRITICAL' as severity,
    'pipeline' as entity_type,
    'encounters_table' as entity_id,
    'stale_data' as issue_type,
    'No new encounters since ' || coalesce(cast(latest_encounter_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_encounter_at)) / 3600 as integer)
        || ' hours old. Total encounters: ' || cast(total_orders as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_encounter_at is null
   or latest_encounter_at < current_timestamp - interval '2 hours'





