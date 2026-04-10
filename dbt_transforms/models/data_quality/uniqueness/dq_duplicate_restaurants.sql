{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_error']
    )
}}

-- Duplicate hospital_ids indicate primary key violations
-- Severity: ERROR - duplicate hospitals cause menu and appointment confusion

with duplicates as (
    select
        restaurant_id,
        count(*) as duplicate_count
    from {{ ref('stg_hospital__hospitals') }}
    group by restaurant_id
    having count(*) > 1
)

select
    'duplicate_hospitals' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(d.restaurant_id as varchar) as entity_id,
    'duplicate_primary_key' as issue_type,
    'hospital ID appears ' || cast(d.duplicate_count as varchar) || ' times in hospitals table'
    as issue_details,
    current_timestamp as checked_at

from duplicates d





