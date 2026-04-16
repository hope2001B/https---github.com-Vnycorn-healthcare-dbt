{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_critical']
    )
}}

-- Duplicate payment_ids indicate primary key violations
-- Severity: CRITICAL - duplicate payments can lead to double-charging

with duplicates as (
    select
        claim_id,
        count(*) as duplicate_count
    from {{ ref('stg_claims__claims') }}
    group by claim_id
    having count(*) > 1
)

select
    'duplicate_payments' as check_name,
    'CRITICAL' as severity,
    'payment' as entity_type,
    cast(d.claim_id as varchar) as entity_id,
    'duplicate_primary_key' as issue_type,
    'Payment ID appears ' || cast(d.duplicate_count as varchar) || ' times in payments table'
    as issue_details,
    current_timestamp as checked_at

from duplicates d





