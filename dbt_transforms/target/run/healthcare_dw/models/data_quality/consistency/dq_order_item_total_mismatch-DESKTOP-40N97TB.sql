
  
  create view "food_delivery"."dev"."dq_order_item_total_mismatch__dbt_tmp" as (
    

-- The sum of appointment item total_prices should match the appointment null::numeric
-- Severity: CRITICAL - item-level totals must reconcile with appointment null::numeric

with appointment_item_sums as (
    select
        order_id,
        sum(line_billed_amount) as calculated_subtotal,
        count(*) as item_count
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    group by order_id
)

select
    'appointment_item_total_mismatch' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.order_id as varchar) as entity_id,
    'amount_mismatch',
    'appointment null::numeric (' || cast(null::numeric as varchar)
        || ') does not match sum of item totals ('
        || cast(ois.calculated_subtotal as varchar)
        || '). Difference: ' || cast(null::numeric - ois.calculated_subtotal as varchar)
        || ' across ' || cast(ois.item_count as varchar) || ' items'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments" o
inner join appointment_item_sums ois
    on o.order_id = ois.order_id
where null::numeric is not null
  and abs(null::numeric - ois.calculated_subtotal) > 0.01
  );
