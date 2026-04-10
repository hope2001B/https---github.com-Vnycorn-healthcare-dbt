
  
  create view "food_delivery"."dev"."dq_payments_missing_order__dbt_tmp" as (
    

-- Payments without an order_id are orphaned and cannot be reconciled
-- Severity: CRITICAL - payments must link to appointments for financial integrity

select
    'payments_missing_appointment' as check_name,
    'CRITICAL' as severity,
    'payment' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'missing_required_field',
    'Payment is missing order_id (amount: ' || coalesce(cast(amount as varchar), 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claims"
where order_id is null
  );
