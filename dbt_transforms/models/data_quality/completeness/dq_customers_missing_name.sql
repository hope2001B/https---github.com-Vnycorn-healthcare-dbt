{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_warning']
    )
}}

-- patients without name fields affect personalization and support
-- Severity: WARNING - names are important but not blocking

select
    'patients_missing_name' as check_name,
    'WARNING' as severity,
    'patient' as entity_type,
    cast(customer_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'patient is missing name information - '
        || case when first_name is null then 'first_name ' else '' end
        || case when last_name is null then 'last_name ' else '' end
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patients') }}
where first_name is null
   or last_name is null





