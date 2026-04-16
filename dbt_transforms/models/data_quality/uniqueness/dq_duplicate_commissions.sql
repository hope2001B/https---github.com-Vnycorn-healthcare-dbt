{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_error']
    )
}}

-- Duplicate reimbursement_rates per appointment indicate processing errors
-- Severity: ERROR - duplicate reimbursement_rates affect hospital payouts

with duplicates as (
    select
        appointment_id,
        facility_id,
        count(*) as duplicate_count,
        sum(commission_amount) as total_reimbursement_rate,
        string_agg(cast(commission_id as varchar), ', ') as reimbursement_rate_ids
    from {{ ref('stg_hospital__hospital_billing_rates') }}
    where appointment_id is not null
    group by appointment_id, facility_id
    having count(*) > 1
)

select
    'duplicate_reimbursement_rates' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'duplicate_per_appointment' as issue_type,
    'appointment has ' || cast(duplicate_count as varchar)
        || ' reimbursement_rate records for hospital ' || cast(facility_id as varchar)
        || ' totaling ' || coalesce(cast(total_reimbursement_rate as varchar), 'N/A')
        || ' (reimbursement_rate_ids: ' || reimbursement_rate_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates





