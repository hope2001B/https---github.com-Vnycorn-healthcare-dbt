
  
  create view "food_delivery"."dev"."dq_driver_delivery_orphans__dbt_tmp" as (
    

-- encounters referencing provider_ids that do not exist in the providers table
-- Severity: CRITICAL - orphaned references indicate data integrity failures

select
    'provider_encounter_orphans' as check_name,
    'CRITICAL' as severity,
    'encounter' as entity_type,
    cast(d.order_id as varchar) as entity_id,
    'orphaned_reference' as issue_type,
    'encounter references non-existent driver_id: ' || cast(d.driver_id as varchar)
        || ' (order_id: ' || coalesce(cast(d.order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments" d
left join "food_delivery"."dev_staging"."stg_provider__providers" dr
    on d.driver_id = dr.driver_id
where d.driver_id is not null
  and dr.driver_id is null
  );
