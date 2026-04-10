
  
  create view "food_delivery"."dev"."dq_scheduled_order_times__dbt_tmp" as (
    

-- Scheduled appointments should have an estimated_wait_time in the future relative to created_at
-- Severity: WARNING - scheduling inconsistencies affect appointment routing

select
    'scheduled_appointment_times' as check_name,
    'WARNING' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'temporal_inconsistency',
    'Scheduled appointment has estimated_wait_time (' || cast(estimated_wait_time as varchar)
        || ') before or equal to created_at (' || cast(created_at as varchar) || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where null::boolean = true
  and estimated_wait_time is not null
  and created_at is not null
  and estimated_wait_time <= created_at
  );
