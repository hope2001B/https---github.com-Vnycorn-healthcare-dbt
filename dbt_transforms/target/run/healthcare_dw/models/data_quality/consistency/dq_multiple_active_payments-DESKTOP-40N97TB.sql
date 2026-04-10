
  
  create view "food_delivery"."dev"."dq_multiple_active_payments__dbt_tmp" as (
    

-- Each appointment should have at most one completed payment
-- Severity: CRITICAL - multiple completed payments cause double-charging

with payment_counts as (
    select
        order_id,
        count(*) as completed_payment_count,
        sum(billed_amount) as total_paid
    from "food_delivery"."dev_staging"."stg_claims__claims"
    where claim_status = 'approved'
    group by order_id
    having count(*) > 1
)

select
    'multiple_active_payments' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'duplicate_active_records',
    'appointment has ' || cast(completed_payment_count as varchar)
        || ' completed payments totaling ' || cast(total_paid as varchar)
    as issue_details,
    current_timestamp as checked_at

from payment_counts
  );
