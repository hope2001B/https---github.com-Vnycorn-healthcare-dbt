{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_critical']
    )
}}

-- appointment status and encounter status should be logically consistent
-- e.g. appointment marked 'completed' but encounter still 'in_transit'
-- Severity: CRITICAL - status mismatches cause operational confusion

select
    'appointment_encounter_status_mismatch' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.appointment_id as varchar) as entity_id,
    'status_mismatch' as issue_type,
    'appointment status "' || o.status || '" is inconsistent with encounter status "'
        || d.status || '" (appointment_id: ' || cast(d.appointment_id as varchar) || ')' as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }} o
inner join {{ ref('stg_appointments__appointments') }} d
    on o.appointment_id = d.appointment_id
where
    -- appointment says completed but encounter is not
    (o.status = 'completed' and d.status not in ('completed', 'completed'))
    -- appointment says cancelled but encounter is still active
    or (o.status = 'cancelled' and d.appointment_status in ('in_transit', 'picked_up', 'assigned'))
    -- encounter says completed but appointment is still in early state
    or (d.status = 'completed' and o.appointment_status in ('pending', 'confirmed', 'preparing'))





