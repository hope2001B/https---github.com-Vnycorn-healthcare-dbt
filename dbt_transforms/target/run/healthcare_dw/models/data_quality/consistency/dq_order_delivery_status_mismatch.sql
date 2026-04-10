
  
  create view "food_delivery"."dev"."dq_order_delivery_status_mismatch__dbt_tmp" as (
    

-- appointment status and encounter status should be logically consistent
-- e.g. appointment marked 'completed' but encounter still 'in_transit'
-- Severity: CRITICAL - status mismatches cause operational confusion

select
    'appointment_encounter_status_mismatch' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.order_id as varchar) as entity_id,
    'status_mismatch' as issue_type,
    'appointment status "' || o.status || '" is inconsistent with encounter status "'
        || d.status || '" (order_id: ' || cast(d.order_id as varchar) || ')' as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments" o
inner join "food_delivery"."dev_staging"."stg_appointments__appointments" d
    on o.appointment_id = d.appointment_id
where
    -- appointment says completed but encounter is not
    (o.status = 'completed' and d.status not in ('completed', 'completed'))
    -- appointment says cancelled but encounter is still active
    or (o.status = 'cancelled' and d.appointment_status in ('in_transit', 'picked_up', 'assigned'))
    -- encounter says completed but appointment is still in early state
    or (d.status = 'completed' and o.appointment_status in ('pending', 'confirmed', 'preparing'))
  );
