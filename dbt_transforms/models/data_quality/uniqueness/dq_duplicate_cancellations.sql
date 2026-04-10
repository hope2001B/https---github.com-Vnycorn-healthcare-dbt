{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_error']
    )
}}

-- Multiple cancellations per appointment indicate processing errors
-- Severity: ERROR - an appointment should only be cancelled once

with duplicates as (
    select
        order_id,
        count(*) as duplicate_count,
        string_agg(cast(event_id as varchar), ', ') as cancellation_ids
    from {{ ref('stg_appointments__appointment_status_events') }}
    where order_id is not null
    group by order_id
    having count(*) > 1
)

select
    'duplicate_cancellations' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'duplicate_per_appointment' as issue_type,
    'appointment has ' || cast(duplicate_count as varchar)
        || ' cancellation records (cancellation_ids: ' || cancellation_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates





