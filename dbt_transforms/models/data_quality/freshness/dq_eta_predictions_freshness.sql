{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_error']
    )
}}

-- Detect if ETA prediction data is stale (no new predictions in 2 hours)
-- Severity: ERROR - ETA predictions should be generated for all active appointments

with freshness_check as (
    select
        max(created_at) as latest_prediction_at,
        count(*) as total_predictions,
        current_timestamp as now
    from {{ ref('stg_appointments__appointments') }}
)

select
    'eta_predictions_freshness' as check_name,
    'ERROR' as severity,
    'pipeline' as entity_type,
    'eta_predictions_table' as entity_id,
    'stale_data' as issue_type,
    'No new ETA predictions since ' || coalesce(cast(latest_prediction_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_prediction_at)) / 3600 as integer)
        || ' hours old. Total predictions: ' || cast(total_predictions as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_prediction_at is null
   or latest_prediction_at < current_timestamp - interval '2 hours'





