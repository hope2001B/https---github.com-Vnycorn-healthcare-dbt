
  
  create view "healthcare"."dev"."dq_cancelled_orders_with_delivery__dbt_tmp" as (
    

-- Cancelled appointments should not have active or completed encounters
-- Severity: ERROR - indicates failed cancellation workflow

select
    'cancelled_appointments_with_encounter' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(o.appointment_id as varchar) as entity_id,
    'status_mismatch' as issue_type,
    'Cancelled appointment has an active/completed encounter (appointment_id: '
        || cast(d.appointment_id as varchar)
        || ', encounter_status: ' || d.status || ')'
    as issue_details,
    current_timestamp as checked_at

from "healthcare"."dev_staging"."stg_appointments__appointments" o
inner join "healthcare"."dev_staging"."stg_appointments__appointments" d
    on o.appointment_id = d.appointment_id
where o.status = 'cancelled'
  and d.appointment_status in ('assigned', 'picked_up', 'in_transit', 'completed', 'completed')
  );
