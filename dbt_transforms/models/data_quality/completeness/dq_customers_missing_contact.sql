{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_error']
    )
}}

-- patients without any contact information cannot receive appointment updates
-- Severity: ERROR - at least one contact method is required

select
    'patients_missing_contact' as check_name,
    'ERROR' as severity,
    'patient' as entity_type,
    cast(customer_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'patient is missing contact information - '
        || case when email is null then 'email ' else '' end
        || case when phone is null then 'phone ' else '' end
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patients') }}
where email is null
   or phone is null





