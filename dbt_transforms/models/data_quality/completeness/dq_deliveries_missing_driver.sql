{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_critical']
    )
}}

-- encounters without a driver_id cannot be assigned or tracked
-- Severity: CRITICAL - a encounter must be assigned to a provider

select
    'encounters_missing_provider' as check_name,
    'CRITICAL' as severity,
    'encounter' as entity_type,
    cast(order_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'encounter is missing driver_id (order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where driver_id is null





