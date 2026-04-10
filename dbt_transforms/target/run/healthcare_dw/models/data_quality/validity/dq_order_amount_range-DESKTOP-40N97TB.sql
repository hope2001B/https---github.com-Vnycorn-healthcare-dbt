
  
  create view "food_delivery"."dev"."dq_order_amount_range__dbt_tmp" as (
    

-- appointment amounts outside a reasonable range for food encounter
-- Severity: ERROR - extreme amounts indicate data errors or fraud

select
    'appointment_amount_range' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'out_of_range',
    case
        when total_amount <= 0 then 'appointment total_amount is non-positive: ' || cast(total_amount as varchar)
        when total_amount > 5000 then 'appointment total_amount exceeds $5,000: ' || cast(total_amount as varchar)
        when null::numeric <= 0 then 'appointment null::numeric is non-positive: ' || cast(null::numeric as varchar)
        when null::numeric > 5000 then 'appointment null::numeric exceeds $5,000: ' || cast(null::numeric as varchar)
    end as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where (total_amount is not null and (total_amount <= 0 or total_amount > 5000))
   or (null::numeric is not null and (null::numeric <= 0 or null::numeric > 5000))
  );
