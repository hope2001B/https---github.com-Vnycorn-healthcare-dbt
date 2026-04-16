{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_critical']
    )
}}

-- appointments without a patient_id indicate broken referential data
-- Severity: CRITICAL - every appointment must be attributable to a patient

select
    'appointments_missing_patient' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'appointment is missing patient_id (appointment_id: ' || coalesce(appointment_id, 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where patient_id is null





