
  
  create view "food_delivery"."dev"."dq_delivery_distance_range__dbt_tmp" as (
    

-- encounter distances outside a reasonable range for food encounter
-- Typical food encounter is under 15 miles; anything over 50 is suspicious
-- Severity: ERROR - impossible distances indicate geocoding or data errors

select
    'encounter_distance_range' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(order_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when distance_miles <= 0 then 'encounter distance is non-positive: ' || cast(distance_miles as varchar) || ' miles'
        when distance_miles > 50 then 'encounter distance exceeds 50 miles: ' || cast(distance_miles as varchar) || ' miles'
    end as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where distance_miles is not null
  and (distance_miles <= 0 or distance_miles > 50)
  );
