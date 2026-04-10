
  
  create view "food_delivery"."dev"."dq_order_item_total_mismatch__dbt_tmp" as (
    

-- Sum of claim line item billed amounts should be close to appointment total_amount
-- Severity: CRITICAL

with appointment_item_sums as (
    select
        customer_id,                                    -- fixed: no order_id in claim_line_items
        sum(line_billed_amount) as calculated_subtotal, -- fixed: was total_price
        count(*) as item_count
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    group by customer_id
)

select
    'appointment_item_total_mismatch' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.appointment_id as varchar) as entity_id,
    'amount_mismatch' as issue_type,
    'appointment adjustment_amount (' || cast(o.adjustment_amount as varchar)
        || ') does not match sum of item totals ('
        || cast(ois.calculated_subtotal as varchar)
        || '). Difference: ' || cast(o.adjustment_amount - ois.calculated_subtotal as varchar)
        || ' across ' || cast(ois.item_count as varchar) || ' items'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments" o
inner join appointment_item_sums ois
    on o.customer_id = ois.customer_id              -- fixed: join on customer_id
where o.adjustment_amount is not null
  and abs(o.adjustment_amount - ois.calculated_subtotal) > 0.01
  );
