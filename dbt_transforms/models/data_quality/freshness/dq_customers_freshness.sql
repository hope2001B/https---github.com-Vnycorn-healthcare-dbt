{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Detect if patient data is stale (no new or updated patients in 24 hours)
-- Severity: WARNING - patient data may update less frequently

with freshness_check as (
    select
        max(greatest(created_at, coalesce(updated_at, created_at))) as latest_patient_activity,
        count(*) as total_patients,
        current_timestamp as now
    from {{ ref('stg_patient__patients') }}
)

select
    'patients_freshness' as check_name,
    'WARNING' as severity,
    'pipeline' as entity_type,
    'patients_table' as entity_id,
    'stale_data' as issue_type,
    'No patient activity since ' || coalesce(cast(latest_patient_activity as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_patient_activity)) / 3600 as integer)
        || ' hours old. Total patients: ' || cast(total_patients as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_patient_activity is null
   or latest_patient_activity < current_timestamp - interval '24 hours'





