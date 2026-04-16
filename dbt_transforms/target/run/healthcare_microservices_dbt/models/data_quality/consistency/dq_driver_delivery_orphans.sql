
  
  create view "healthcare"."dev"."dq_driver_delivery_orphans__dbt_tmp" as (
    

-- encounters referencing provider_ids that do not exist in the providers table
-- Severity: CRITICAL - orphaned references indicate data integrity failures

select
    'provider_encounter_orphans' as check_name,
    'CRITICAL' as severity,
    'encounter' as entity_type,
    cast(d.appointment_id as varchar) as entity_id,
    'orphaned_reference' as issue_type,
    'encounter references non-existent provider_id: ' || cast(d.provider_id as varchar)
        || ' (appointment_id: ' || coalesce(cast(d.appointment_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "healthcare"."dev_staging"."stg_appointments__appointments" d
left join "healthcare"."dev_staging"."stg_provider__providers" dr
    on d.provider_id = dr.provider_id
where d.provider_id is not null
  and dr.provider_id is null
  );
