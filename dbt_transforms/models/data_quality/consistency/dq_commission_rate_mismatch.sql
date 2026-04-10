{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_error']
    )
}}

-- reimbursement_rate amount should equal commission_rate * order_amount
-- Severity: ERROR - reimbursement_rate calculation errors affect hospital payouts

select
    'reimbursement_rate_rate_mismatch' as check_name,
    'ERROR' as severity,
    'reimbursement_rate' as entity_type,
    cast(commission_id as varchar) as entity_id,
    'calculation_mismatch' as issue_type,
    'reimbursement_rate amount (' || cast(commission_amount as varchar)
        || ') does not match rate * order_amount ('
        || cast(commission_rate as varchar) || ' * ' || cast(order_amount as varchar)
        || ' = ' || cast(round(commission_rate * order_amount, 2) as varchar)
        || '). Difference: ' || cast(round(commission_amount - (commission_rate * order_amount), 2) as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospital_billing_rates') }}
where commission_amount is not null
  and commission_rate is not null
  and order_amount is not null
  and abs(commission_amount - (commission_rate * order_amount)) > 0.01





