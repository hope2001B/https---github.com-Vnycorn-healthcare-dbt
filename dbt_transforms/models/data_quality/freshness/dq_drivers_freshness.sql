{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Detect if provider data is stale (no updates in 7 days)
-- Severity: WARNING - provider data changes less frequently

with freshness_check as (
    select
        max(greatest(created_at, coalesce(updated_at, created_at))) as latest_provider_activity,
        count(*) as total_providers,
        current_timestamp as now
    from {{ ref('stg_provider__providers') }}
)

select
    'providers_freshness' as check_name,
    'WARNING' as severity,
    'pipeline' as entity_type,
    'providers_table' as entity_id,
    'stale_data' as issue_type,
    'No provider data updates since ' || coalesce(cast(latest_provider_activity as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_provider_activity)) / 86400 as integer)
        || ' days old. Total providers: ' || cast(total_providers as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_provider_activity is null
   or latest_provider_activity < current_timestamp - interval '7 days'





