
  
  create view "food_delivery"."dev"."dq_discount_range__dbt_tmp" as (
    

-- Discount amount should not exceed the appointment null::numeric
-- Severity: ERROR - over-discounting causes negative appointment values

select
    'discount_range' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'out_of_range',
    case
        when discount_amount < 0
            then 'appointment has negative discount_amount: ' || cast(discount_amount as varchar)
        when discount_amount > null::numeric
            then 'appointment discount (' || cast(discount_amount as varchar)
                || ') exceeds null::numeric (' || cast(null::numeric as varchar) || ')'
    end as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where discount_amount is not null
  and null::numeric is not null
  and (discount_amount < 0 or discount_amount > null::numeric)
  );
