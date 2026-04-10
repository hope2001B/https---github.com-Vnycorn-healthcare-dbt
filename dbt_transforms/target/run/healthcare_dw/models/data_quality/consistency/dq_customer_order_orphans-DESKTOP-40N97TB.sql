
  
  create view "food_delivery"."dev"."dq_customer_order_orphans__dbt_tmp" as (
    

-- appointments referencing patient_ids that do not exist in the patients table
-- Severity: CRITICAL - orphaned references indicate data integrity failures

select
    'patient_appointment_orphans' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.order_id as varchar) as entity_id,
    'orphaned_reference',
    'appointment references non-existent customer_id: ' || cast(o.customer_id as varchar)
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments" o
left join "food_delivery"."dev_staging"."stg_patient__patients" c
    on o.customer_id = c.customer_id
where o.customer_id is not null
  and c.customer_id is null
  );
