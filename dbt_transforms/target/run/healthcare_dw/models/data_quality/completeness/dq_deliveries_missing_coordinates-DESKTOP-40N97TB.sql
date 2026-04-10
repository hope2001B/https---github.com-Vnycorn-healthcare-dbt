
  
  create view "food_delivery"."dev"."dq_deliveries_missing_coordinates__dbt_tmp" as (
    

-- encounters without pickup or dropoff coordinates cannot be routed
-- Severity: ERROR - coordinates are critical for logistics

select
    'encounters_missing_coordinates' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(order_id as varchar) as entity_id,
    'missing_required_field',
    'encounter is missing coordinates - '
        || case when pickup_lat is null then 'pickup_lat ' else '' end
        || case when pickup_lng is null then 'pickup_lng ' else '' end
        || case when dropoff_lat is null then 'dropoff_lat ' else '' end
        || case when dropoff_lng is null then 'dropoff_lng ' else '' end
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where pickup_lat is null
   or pickup_lng is null
   or dropoff_lat is null
   or dropoff_lng is null
  );
