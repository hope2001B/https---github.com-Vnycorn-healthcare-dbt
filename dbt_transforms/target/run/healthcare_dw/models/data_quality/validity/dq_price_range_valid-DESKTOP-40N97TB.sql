
  
  create view "food_delivery"."dev"."dq_price_range_valid__dbt_tmp" as (
    

-- Menu item prices should be positive
-- Severity: ERROR - non-positive prices break appointment total calculations

select
    'price_range_valid' as check_name,
    'ERROR' as severity,
    'appointment_item' as entity_type,
    cast(appointment_item_id as varchar) as entity_id,
    'out_of_range',
    'Item unit_price is non-positive: ' || cast(unit_price as varchar)
        || ' (item: ' || coalesce(item_name, 'N/A')
        || ', order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
where unit_price is not null
  and unit_price <= 0
  );
