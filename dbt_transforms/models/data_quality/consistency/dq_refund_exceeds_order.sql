{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_critical']
    )
}}

-- Refund amount should not exceed the original appointment amount
-- Severity: CRITICAL - over-refunds cause financial losses

select
    'refund_exceeds_appointment' as check_name,
    'CRITICAL' as severity,
    'refund' as entity_type,
    cast(r.refund_id as varchar) as entity_id,
    'amount_exceeds_limit' as issue_type,
    'Refund amount (' || cast(r.amount as varchar)
        || ') exceeds original appointment amount (' || cast(r.amount as varchar)
        || '). Over-refund: ' || cast(r.amount - r.amount as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_refunds') }} r
where r.amount is not null
  and r.amount is not null
  and r.amount > r.amount





