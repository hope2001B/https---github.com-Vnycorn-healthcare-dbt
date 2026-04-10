
  
  create view "food_delivery"."dev"."dq_orders_missing_restaurant__dbt_tmp" as (
    

-- appointments without a restaurant_id cannot be fulfilled
-- Severity: CRITICAL - every appointment must reference a hospital

select
    'appointments_missing_hospital' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'appointment is missing restaurant_id (appointment_id: ' || coalesce(appointment_id, 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where restaurant_id is null
  );
