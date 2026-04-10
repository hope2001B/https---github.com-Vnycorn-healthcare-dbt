
  
  create view "food_delivery"."dev"."dq_payment_amount_mismatch__dbt_tmp" as (
    

-- Payment amount should match the appointment total_amount
-- Severity: CRITICAL - payment-appointment amount discrepancies cause financial issues

select
    'payment_amount_mismatch' as check_name,
    'CRITICAL' as severity,
    'payment' as entity_type,
    cast(p.order_item_id as varchar) as entity_id,
    'amount_mismatch' as issue_type,
    'Payment amount (' || cast(p.adjustment_amount as varchar)
        || ') does not match appointment total_amount ('
        || cast(o.total_amount as varchar)
        || '). Difference: ' || cast(p.adjustment_amount - o.total_amount as varchar)
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claims" p
inner join "food_delivery"."dev_staging"."stg_appointments__appointments" o
    on p.order_id = o.appointment_id
where p.adjustment_amount is not null
  and o.total_amount is not null
  and p.claim_status = 'completed'
  and abs(p.adjustment_amount - o.total_amount) > 0.01
  );
