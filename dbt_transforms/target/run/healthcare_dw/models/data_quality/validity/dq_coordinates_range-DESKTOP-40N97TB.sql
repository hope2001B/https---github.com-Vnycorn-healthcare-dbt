
  
  create view "food_delivery"."dev"."dq_coordinates_range__dbt_tmp" as (
    

-- Latitude must be between -90 and 90, longitude between -180 and 180
-- Severity: ERROR - invalid coordinates break all geospatial calculations

select
    'coordinates_range' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(order_id as varchar) as entity_id,
    'out_of_range',
    'Invalid coordinates - '
        || case when pickup_lat < -90 or pickup_lat > 90
            then 'pickup_lat: ' || cast(pickup_lat as varchar) || ' ' else '' end
        || case when pickup_lng < -180 or pickup_lng > 180
            then 'pickup_lng: ' || cast(pickup_lng as varchar) || ' ' else '' end
        || case when dropoff_lat < -90 or dropoff_lat > 90
            then 'dropoff_lat: ' || cast(dropoff_lat as varchar) || ' ' else '' end
        || case when dropoff_lng < -180 or dropoff_lng > 180
            then 'dropoff_lng: ' || cast(dropoff_lng as varchar) || ' ' else '' end
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where (pickup_lat is not null and (pickup_lat < -90 or pickup_lat > 90))
   or (pickup_lng is not null and (pickup_lng < -180 or pickup_lng > 180))
   or (dropoff_lat is not null and (dropoff_lat < -90 or dropoff_lat > 90))
   or (dropoff_lng is not null and (dropoff_lng < -180 or dropoff_lng > 180))
  );
