{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_critical']
    )
}}

-- Refunds without an amount cannot be processed or reconciled
-- Severity: CRITICAL - refund amount is essential for financial processing

select
    'refunds_missing_amount' as check_name,
    'CRITICAL' as severity,
    'refund' as entity_type,
    cast(refund_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'Refund is missing amount (appointment_id: ' || coalesce(cast(appointment_id as varchar), 'N/A')
        || ', amount: ' || coalesce(cast(amount as varchar), 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_claims__claim_refunds') }}
where amount is null





