
  
  create view "food_delivery"."dev"."dq_quantity_range__dbt_tmp" as (
    

-- appointment item quantity should be between 1 and 100
-- Severity: ERROR - invalid quantities break appointment calculations

select
    'quantity_range' as check_name,
    'ERROR' as severity,
    'appointment_item' as entity_type,
    cast(appointment_item_id as varchar) as entity_id,
    'out_of_range',
    'Item quantity is out of valid range (1-100): ' || cast(quantity as varchar)
        || ' (item: ' || coalesce(item_name, 'N/A')
        || ', order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
where quantity is not null
  and (quantity <= 0 or quantity > 100)
  );
