
  
  create view "food_delivery"."dev"."dq_delivery_distance_vs_coordinates__dbt_tmp" as (
    

-- The reported distance_miles should be roughly consistent with the distance
-- calculated from pickup/dropoff coordinates (using Haversine approximation)
-- Severity: WARNING - large discrepancies suggest data issues

with distance_check as (
    select
        order_id,
        order_id,
        distance_miles,
        pickup_lat,
        pickup_lng,
        dropoff_lat,
        dropoff_lng,
        -- Haversine approximation in miles
        3959 * acos(
            least(1.0, greatest(-1.0,
                cos(radians(pickup_lat)) * cos(radians(dropoff_lat))
                * cos(radians(dropoff_lng) - radians(pickup_lng))
                + sin(radians(pickup_lat)) * sin(radians(dropoff_lat))
            ))
        ) as calculated_distance_miles
    from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where pickup_lat is not null
      and pickup_lng is not null
      and dropoff_lat is not null
      and dropoff_lng is not null
      and distance_miles is not null
      and distance_miles > 0
)

select
    'encounter_distance_vs_coordinates' as check_name,
    'WARNING' as severity,
    'encounter' as entity_type,
    cast(order_id as varchar) as entity_id,
    'distance_inconsistency',
    'Reported distance (' || cast(round(distance_miles, 2) as varchar)
        || ' mi) differs significantly from coordinate-calculated distance ('
        || cast(round(calculated_distance_miles, 2) as varchar)
        || ' mi). Ratio: ' || cast(round(distance_miles / nullif(calculated_distance_miles, 0), 2) as varchar)
    as issue_details,
    current_timestamp as checked_at

from distance_check
where calculated_distance_miles > 0.1
  and (
      distance_miles > calculated_distance_miles * 3
      or distance_miles < calculated_distance_miles * 0.3
  )
  );
