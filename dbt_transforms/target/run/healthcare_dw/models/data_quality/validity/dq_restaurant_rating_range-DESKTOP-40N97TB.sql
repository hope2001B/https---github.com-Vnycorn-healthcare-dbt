
  
  create view "food_delivery"."dev"."dq_restaurant_rating_range__dbt_tmp" as (
    

-- hospital null::numeric should be between 0 and 5
-- Severity: ERROR - out-of-range ratings break search ranking

select
    'hospital_rating_range' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(restaurant_id as varchar) as entity_id,
    'out_of_range',
    'hospital null::numeric is out of valid range (0-5): ' || cast(null::numeric as varchar)
        || ' (name: ' || coalesce(restaurant_name, 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_hospital__hospitals"
where null::numeric is not null
  and (null::numeric < 0 or null::numeric > 5)
  );
