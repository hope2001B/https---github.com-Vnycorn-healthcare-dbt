{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_warning']
    )
}}

-- Emails should match a basic valid format (contains @ and domain with period)
-- Severity: WARNING - invalid emails may still be functional in some cases

select
    'email_format' as check_name,
    'WARNING' as severity,
    'patient' as entity_type,
    cast(patient_id as varchar) as entity_id,
    'invalid_format' as issue_type,
    'patient email does not match valid format: "' || email || '"'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patients') }}
where email is not null
  and not regexp_matches(email, '^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')

union all

select
    'email_format' as check_name,
    'WARNING' as severity,
    'provider' as entity_type,
    cast(provider_id as varchar) as entity_id,
    'invalid_format' as issue_type,
    'provider email does not match valid format: "' || email || '"'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__providers') }}
where email is not null
  and not regexp_matches(email, '^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')





