
  
  create view "food_delivery"."dev"."dq_payment_status_valid__dbt_tmp" as (
    

-- Payment status should be one of the defined valid values
-- Severity: ERROR - invalid status values break financial processing

select
    'payment_status_valid' as check_name,
    'ERROR' as severity,
    'payment' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'invalid_enum_value',
    'Payment has invalid status value: "' || coalesce(status, 'NULL') || '"'
        || '. Expected one of: pending, processing, completed, failed, cancelled, refunded'
        || ' (order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claims"
where claim_status is null
   or status not in (
       'pending', 'processing', 'completed', 'failed',
       'cancelled', 'refunded'
   )
  );
