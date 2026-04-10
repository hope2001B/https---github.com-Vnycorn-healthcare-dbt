
  
  create view "food_delivery"."dev"."dq_order_items_missing_price__dbt_tmp" as (
    

-- appointment items without pricing data break financial calculations
-- Severity: CRITICAL - pricing is essential for appointment totals

select
    'appointment_items_missing_price' as check_name,
    'CRITICAL' as severity,
    'appointment_item' as entity_type,
    cast(appointment_item_id as varchar) as entity_id,
    'missing_required_field',
    'appointment item is missing pricing - '
        || case when unit_price is null then 'unit_price ' else '' end
        || case when line_billed_amount is null then 'line_billed_amount ' else '' end
        || '(order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
where unit_price is null
   or line_billed_amount is null
  );
