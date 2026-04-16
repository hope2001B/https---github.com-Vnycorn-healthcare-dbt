
  
  create view "healthcare"."dev"."dq_duplicate_refunds__dbt_tmp" as (
    

-- Multiple refunds per appointment may indicate processing errors
-- Severity: CRITICAL - duplicate refunds cause financial losses

with duplicates as (
    select
        appointment_id,
        count(*) as duplicate_count,
        sum(amount) as total_refunded,
        string_agg(cast(refund_id as varchar), ', ') as refund_ids
    from "healthcare"."dev_staging"."stg_claims__claim_refunds"
    where appointment_id is not null
    group by appointment_id
    having count(*) > 1
)

select
    'duplicate_refunds' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'duplicate_per_appointment' as issue_type,
    'appointment has ' || cast(duplicate_count as varchar)
        || ' refund records totaling ' || coalesce(cast(total_refunded as varchar), 'N/A')
        || ' (refund_ids: ' || refund_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
  );
