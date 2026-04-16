{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_warning']
    )
}}

-- Phone numbers should match a basic valid format (digits, optional +, spaces, dashes)
-- At minimum 7 digits, at most 15 digits (E.164 standard)
-- Severity: WARNING - invalid phone numbers may affect communication

select
    'phone_format' as check_name,
    'WARNING' as severity,
    'patient' as entity_type,
    cast(patient_id as varchar) as entity_id,
    'invalid_format' as issue_type,
    'patient phone does not match valid format: "' || phone || '"'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patients') }}
where phone is not null
  and not regexp_matches(regexp_replace(phone, '[^0-9]', '', 'g'), '^[0-9]{7,15}$')

union all

select
    'phone_format' as check_name,
    'WARNING' as severity,
    'provider' as entity_type,
    cast(provider_id as varchar) as entity_id,
    'invalid_format' as issue_type,
    'provider phone does not match valid format: "' || phone || '"'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__providers') }}
where phone is not null
  and not regexp_matches(regexp_replace(phone, '[^0-9]', '', 'g'), '^[0-9]{7,15}$')





