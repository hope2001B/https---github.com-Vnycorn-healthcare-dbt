{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_warning']
    )
}}

-- Duplicate ticket_ids indicate primary key violations
-- Severity: WARNING - duplicate tickets inflate support metrics

with duplicates as (
    select
        ticket_id,
        count(*) as duplicate_count
    from {{ ref('stg_grievances__grievance_tickets') }}
    group by ticket_id
    having count(*) > 1
)

select
    'duplicate_tickets' as check_name,
    'WARNING' as severity,
    'support_ticket' as entity_type,
    cast(d.ticket_id as varchar) as entity_id,
    'duplicate_primary_key' as issue_type,
    'Ticket ID appears ' || cast(d.duplicate_count as varchar) || ' times in support_tickets table'
    as issue_details,
    current_timestamp as checked_at

from duplicates d





