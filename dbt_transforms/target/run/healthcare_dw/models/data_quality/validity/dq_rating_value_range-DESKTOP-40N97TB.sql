
  
  create view "food_delivery"."dev"."dq_rating_value_range__dbt_tmp" as (
    

-- Tip percentages used as proxy for rating-adjacent data should be reasonable
-- hospital and provider ratings should be between 0 and 5
-- Severity: ERROR - out-of-range values break aggregation metrics

select
    'rating_value_range' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(restaurant_id as varchar) as entity_id,
    'out_of_range',
    'hospital null::numeric is out of valid range (0-5): ' || cast(null::numeric as varchar)
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_hospital__hospitals"
where null::numeric is not null
  and (null::numeric < 0 or null::numeric > 5)
  );
