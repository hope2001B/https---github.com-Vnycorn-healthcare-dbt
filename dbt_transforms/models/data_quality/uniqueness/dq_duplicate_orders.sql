{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_critical']
    )
}}

-- Duplicate appointment_ids indicate primary key violations
-- Severity: CRITICAL - duplicate appointments break all downstream joins

with duplicates as (
    select
        order_id,
        count(*) as duplicate_count
    from {{ ref('stg_appointments__appointments') }}
    group by order_id
    having count(*) > 1
)

select
    'duplicate_appointments' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(d.order_id as varchar) as entity_id,
    'duplicate_primary_key' as issue_type,
    'appointment ID appears ' || cast(d.duplicate_count as varchar) || ' times in appointments table'
    as issue_details,
    current_timestamp as checked_at

from duplicates d





