{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_critical']
    )
}}

-- appointments referencing patient_ids that do not exist in the patients table
-- Severity: CRITICAL - orphaned references indicate data integrity failures

select
    'patient_appointment_orphans' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(o.appointment_id as varchar) as entity_id,
    'orphaned_reference' as issue_type,
    'appointment references non-existent patient_id: ' || cast(o.patient_id as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }} o
left join {{ ref('stg_patient__patients') }} c
    on 1=0
where o.patient_id is not null
  and c.patient_id is null






