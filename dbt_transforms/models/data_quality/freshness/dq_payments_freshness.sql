{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_critical']
    )
}}

-- Detect if payment data is stale (no new payments in 2 hours)
-- Severity: CRITICAL - payments should flow alongside appointments

with freshness_check as (
    select
        max(created_at) as latest_payment_at,
        count(*) as total_payments,
        current_timestamp as now
    from {{ ref('stg_claims__claims') }}
)

select
    'payments_freshness' as check_name,
    'CRITICAL' as severity,
    'pipeline' as entity_type,
    'payments_table' as entity_id,
    'stale_data' as issue_type,
    'No new payments since ' || coalesce(cast(latest_payment_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_payment_at)) / 3600 as integer)
        || ' hours old. Total payments: ' || cast(total_payments as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_payment_at is null
   or latest_payment_at < current_timestamp - interval '2 hours'





