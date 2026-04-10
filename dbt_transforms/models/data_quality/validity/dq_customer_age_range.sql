{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- patient age must be at least 13 (legal minimum) and at most 120
-- Severity: ERROR - invalid ages indicate data entry or identity verification issues

select
    'patient_age_range' as check_name,
    'ERROR' as severity,
    'patient' as entity_type,
    cast(customer_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'patient age is out of valid range (13-120): '
        || cast(extract(year from age(current_date, date_of_birth)) as integer)
        || ' years (date_of_birth: ' || cast(date_of_birth as varchar) || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patients') }}
where date_of_birth is not null
  and (
      extract(year from age(current_date, date_of_birth)) < 13
      or extract(year from age(current_date, date_of_birth)) > 120
  )





