{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_warning']
    )
}}

-- Support tickets without priority or status cannot be properly triaged
-- Severity: WARNING - categorization is important for support operations

select
    'tickets_missing_category' as check_name,
    'WARNING' as severity,
    'support_ticket' as entity_type,
    cast(ticket_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'Support ticket is missing categorization - '
        || case when priority_id is null then 'priority_id ' else '' end
        || case when status_id is null then 'status_id ' else '' end
        || '(appointment_id: ' || coalesce(cast(appointment_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_grievances__grievance_tickets') }}
where priority_id is null
   or status_id is null





