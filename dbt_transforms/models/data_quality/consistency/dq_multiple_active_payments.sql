{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_critical']
    )
}}

-- Each appointment should have at most one completed payment
-- Severity: CRITICAL - multiple completed payments cause double-charging

with payment_counts as (
    select
        order_id,
        count(*) as completed_payment_count,
        sum(adjustment_amount) as total_paid
    from {{ ref('stg_claims__claims') }}
    where 1=1 -- status filter removed
    group by order_id
    having count(*) > 1
)

select
    'multiple_active_payments' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'duplicate_active_records' as issue_type,
    'appointment has ' || cast(completed_payment_count as varchar)
        || ' completed payments totaling ' || cast(total_paid as varchar)
    as issue_details,
    current_timestamp as checked_at

from payment_counts





