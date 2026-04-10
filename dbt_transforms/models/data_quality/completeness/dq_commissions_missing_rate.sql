{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_error']
    )
}}

-- reimbursement_rates without a rate cannot be properly calculated
-- Severity: ERROR - reimbursement_rate rate is required for revenue share calculations

select
    'reimbursement_rates_missing_rate' as check_name,
    'ERROR' as severity,
    'reimbursement_rate' as entity_type,
    cast(commission_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'reimbursement_rate is missing rate or amount - '
        || case when commission_rate is null then 'commission_rate ' else '' end
        || case when commission_amount is null then 'commission_amount ' else '' end
        || '(restaurant_id: ' || coalesce(cast(restaurant_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospital_billing_rates') }}
where commission_rate is null
   or commission_amount is null





