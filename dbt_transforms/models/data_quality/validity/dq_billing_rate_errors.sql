{{
    config(
        materialized='view',
        tags=['data_quality', 'business_rules', 'error']
    )
}}
/*
    Data Quality Check: Reimbursement Rate Calculation Errors
    Description: Identifies facility reimbursement rate records where the
    calculated amount doesn't match the expected rate.
    Severity: ERROR
    - Reimbursement rate errors affect facility payouts
    - May indicate calculation bugs
    Remediation Steps:
    1. Verify reimbursement rate for facility
    2. Check for rate change during period
    3. Recalculate and adjust if needed
*/
with facility_reimbursement_rates as (
    select
        commission_id,
        facility_id,
        appointment_id,
        order_amount,
        commission_rate,
        commission_amount,
        created_at
    from {{ ref('stg_hospital__hospital_billing_rates') }}
),
expected_vs_actual as (
    select
        commission_id,
        facility_id,
        appointment_id,
        order_amount,
        commission_rate,
        commission_amount as recorded_reimbursement_rate,
        order_amount * commission_rate as expected_reimbursement_rate,
        commission_amount - (order_amount * commission_rate) as difference,
        created_at
    from facility_reimbursement_rates
    where order_amount > 0
),
reimbursement_rate_errors as (
    select
        *,
        case
            when abs(difference) > 1 then 'SIGNIFICANT_DIFFERENCE'
            when abs(difference) > 0.10 then 'MINOR_DIFFERENCE'
            when commission_rate < 0 or commission_rate > 0.5 then 'INVALID_RATE'
            else null
        end as issue_type
    from expected_vs_actual
)
select
    'dq_billing_rate_errors' as check_name,
    case
        when issue_type = 'SIGNIFICANT_DIFFERENCE' then 'ERROR'
        when issue_type = 'INVALID_RATE' then 'ERROR'
        else 'WARNING'
    end as severity,
    commission_id,
    facility_id,
    appointment_id,
    order_amount,
    commission_rate,
    recorded_reimbursement_rate,
    round(expected_reimbursement_rate, 2) as expected_reimbursement_rate,
    round(difference, 2) as difference,
    created_at,
    issue_type,
    case
        when issue_type = 'SIGNIFICANT_DIFFERENCE' then 'Reimbursement rate differs by > $1 - investigate'
        when issue_type = 'INVALID_RATE' then 'Reimbursement rate invalid - verify rate'
        else 'Minor rounding difference - may be acceptable'
    end as remediation,
    current_timestamp as checked_at
from reimbursement_rate_errors
where issue_type is not null
order by abs(difference) desc

