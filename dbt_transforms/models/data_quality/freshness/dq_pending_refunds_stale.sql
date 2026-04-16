{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_error']
    )
}}

-- Refunds stuck in pending status for more than 24 hours
-- Severity: ERROR - delayed refunds cause patient dissatisfaction

select
    'pending_refunds_stale' as check_name,
    'ERROR' as severity,
    'refund' as entity_type,
    cast(refund_id as varchar) as entity_id,
    'stuck_status' as issue_type,
    'Refund has been pending since ' || cast(created_at as varchar)
        || ' (' || cast(extract(epoch from (current_timestamp - created_at)) / 3600 as integer)
        || ' hours). Amount: ' || coalesce(cast(amount as varchar), 'N/A')
        || ', appointment: ' || coalesce(cast(appointment_id as varchar), 'N/A')
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_refunds') }}
where status = 'pending'
  and created_at < current_timestamp - interval '24 hours'





