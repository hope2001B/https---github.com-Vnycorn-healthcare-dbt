{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_critical']
    )
}}

-- appointments referencing hospital_ids that do not exist in the hospitals table
-- Severity: CRITICAL - orphaned references indicate data integrity failures

select
    'hospital_appointment_orphans' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.appointment_id as varchar) as entity_id,
    'orphaned_reference' as issue_type,
    'appointment references non-existent facility_id: ' || cast(o.facility_id as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }} o
left join {{ ref('stg_hospital__hospitals') }} r
    on o.facility_id = r.facility_id
where o.facility_id is not null
  and r.facility_id is null





