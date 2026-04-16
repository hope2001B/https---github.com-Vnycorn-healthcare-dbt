{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_error']
    )
}}

-- updated_at should never be before created_at
-- Severity: ERROR - temporal inversion indicates data corruption

select
    'appointment_created_updated_sequence' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'temporal_inconsistency' as issue_type,
    'appointment updated_at (' || cast(updated_at as varchar)
        || ') is before created_at (' || cast(created_at as varchar) || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where updated_at is not null
  and created_at is not null
  and updated_at < created_at





