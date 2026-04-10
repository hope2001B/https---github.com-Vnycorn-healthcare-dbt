{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Detect if tips/ratings data is stale (no new records in 6 hours)
-- Severity: WARNING - ratings data may lag behind appointment completion

with freshness_check as (
    select
        max(created_at) as latest_rating_at,
        count(*) as total_ratings,
        current_timestamp as now
    from {{ ref('stg_claims__claim_line_items') }}
)

select
    'ratings_freshness' as check_name,
    'WARNING' as severity,
    'pipeline' as entity_type,
    'tips_table' as entity_id,
    'stale_data' as issue_type,
    'No new tips/ratings since ' || coalesce(cast(latest_rating_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_rating_at)) / 3600 as integer)
        || ' hours old. Total records: ' || cast(total_ratings as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_rating_at is null
   or latest_rating_at < current_timestamp - interval '6 hours'





