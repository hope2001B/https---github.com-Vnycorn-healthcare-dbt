
  
  create view "food_delivery"."dev"."dq_restaurant_order_orphans__dbt_tmp" as (
    

-- appointments referencing hospital_ids that do not exist in the hospitals table
-- Severity: CRITICAL - orphaned references indicate data integrity failures

select
    'hospital_appointment_orphans' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.order_id as varchar) as entity_id,
    'orphaned_reference' as issue_type,
    'appointment references non-existent restaurant_id: ' || cast(o.restaurant_id as varchar)
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments" o
left join "food_delivery"."dev_staging"."stg_hospital__hospitals" r
    on o.restaurant_id = r.restaurant_id
where o.restaurant_id is not null
  and r.restaurant_id is null
  );
