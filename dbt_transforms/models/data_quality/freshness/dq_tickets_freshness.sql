{{
    config(
        materialized='view',
        tags=['data_quality', 'freshness', 'severity_warning']
    )
}}

-- Detect if support ticket data is stale (no new tickets in 6 hours)
-- Severity: WARNING - support tickets should flow continuously during operations

with freshness_check as (
    select
        max(created_at) as latest_ticket_at,
        count(*) as total_tickets,
        current_timestamp as now
    from {{ ref('stg_grievances__grievance_tickets') }}
)

select
    'tickets_freshness' as check_name,
    'WARNING' as severity,
    'pipeline' as entity_type,
    'tickets_table' as entity_id,
    'stale_data' as issue_type,
    'No new support tickets since ' || coalesce(cast(latest_ticket_at as varchar), 'NEVER')
        || '. Data is '
        || cast(extract(epoch from (now - latest_ticket_at)) / 3600 as integer)
        || ' hours old. Total tickets: ' || cast(total_tickets as varchar)
    as issue_details,
    current_timestamp as checked_at

from freshness_check
where latest_ticket_at is null
   or latest_ticket_at < current_timestamp - interval '6 hours'





