{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- reimbursement_rate rate should be between 0 and 1 (0% to 100%)
-- Severity: ERROR - invalid reimbursement_rate rates cause incorrect revenue calculations

select
    'reimbursement_rate_rate_range' as check_name,
    'ERROR' as severity,
    'reimbursement_rate' as entity_type,
    cast(commission_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'reimbursement_rate rate is outside valid range (0-1): ' || cast(commission_rate as varchar)
        || ' (facility_id: ' || coalesce(cast(facility_id as varchar), 'N/A')
        || ', appointment_id: ' || coalesce(cast(appointment_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospital_billing_rates') }}
where commission_rate is not null
  and (commission_rate < 0 or commission_rate > 1)





