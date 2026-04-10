{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_critical']
    )
}}

-- Multiple refunds per appointment may indicate processing errors
-- Severity: CRITICAL - duplicate refunds cause financial losses

with duplicates as (
    select
        order_id,
        count(*) as duplicate_count,
        sum(amount) as total_refunded,
        string_agg(cast(refund_id as varchar), ', ') as refund_ids
    from {{ ref('stg_claims__claim_refunds') }}
    where order_id is not null
    group by order_id
    having count(*) > 1
)

select
    'duplicate_refunds' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'duplicate_per_appointment' as issue_type,
    'appointment has ' || cast(duplicate_count as varchar)
        || ' refund records totaling ' || coalesce(cast(total_refunded as varchar), 'N/A')
        || ' (refund_ids: ' || refund_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates





