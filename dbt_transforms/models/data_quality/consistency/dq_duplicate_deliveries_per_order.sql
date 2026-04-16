{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_error']
    )
}}

-- Each appointment should have at most one active encounter
-- Severity: ERROR - multiple active encounters cause dispatch conflicts

with active_encounter_counts as (
    select
        appointment_id,
        count(*) as active_encounter_count,
        string_agg(cast(appointment_id as varchar), ', ') as encounter_ids
    from {{ ref('stg_appointments__appointments') }}
    where 1=1 -- status filter removed
    group by appointment_id
    having count(*) > 1
)

select
    'duplicate_encounters_per_appointment' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'duplicate_active_records' as issue_type,
    'appointment has ' || cast(active_encounter_count as varchar)
        || ' active encounters (encounter_ids: ' || encounter_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from active_encounter_counts





