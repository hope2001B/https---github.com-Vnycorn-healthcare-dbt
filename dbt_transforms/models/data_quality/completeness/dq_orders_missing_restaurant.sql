{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_critical']
    )
}}

-- appointments without a facility_id cannot be fulfilled
-- Severity: CRITICAL - every appointment must reference a hospital

select
    'appointments_missing_hospital' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'appointment is missing facility_id (appointment_id: ' || coalesce(appointment_id, 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where facility_id is null





