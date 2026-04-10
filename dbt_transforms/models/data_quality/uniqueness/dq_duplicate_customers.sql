{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_error']
    )
}}

-- Duplicate patient records by email indicate account merging issues
-- Severity: ERROR - duplicate patients cause fragmented appointment history

with duplicates as (
    select
        lower(email) as email_lower,
        count(*) as duplicate_count,
        string_agg(cast(customer_id as varchar), ', ') as patient_ids
    from {{ ref('stg_patient__patients') }}
    where email is not null
    group by lower(email)
    having count(*) > 1
)

select
    'duplicate_patients' as check_name,
    'ERROR' as severity,
    'patient' as entity_type,
    patient_ids as entity_id,
    'duplicate_natural_key' as issue_type,
    'Email "' || email_lower || '" is shared by ' || cast(duplicate_count as varchar)
        || ' patient records (IDs: ' || patient_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates





