
  
  create view "food_delivery"."dev"."dq_unresolved_tickets_stale__dbt_tmp" as (
    

-- Support tickets open for more than 48 hours without resolution
-- Severity: ERROR - long-open tickets indicate support backlog

select
    'unresolved_tickets_stale' as check_name,
    'ERROR' as severity,
    'support_ticket' as entity_type,
    cast(ticket_id as varchar) as entity_id,
    'stuck_status' as issue_type,
    'Support ticket has been unresolved since ' || cast(created_at as varchar)
        || ' (' || cast(extract(epoch from (current_timestamp - created_at)) / 3600 as integer)
        || ' hours). First response: '
        || coalesce(cast(first_response_at as varchar), 'NONE')
        || ', patient: ' || coalesce(cast(customer_id as varchar), 'N/A')
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
where resolved_at is null
  and created_at < current_timestamp - interval '48 hours'
  );
