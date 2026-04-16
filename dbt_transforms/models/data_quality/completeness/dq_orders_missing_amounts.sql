{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_critical']
    )
}}

-- appointments with null financial amounts break revenue reporting
-- Severity: CRITICAL - amounts are essential for financial integrity

select
    'appointments_missing_amounts' as check_name,
    'CRITICAL' as severity,
    'appointment' as entity_type,
    cast(appointment_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'appointment is missing financial amounts - '
        || case when adjustment_amount is null then 'adjustment_amount ' else '' end
        || case when cast(null as numeric) is null then 'cast(null as numeric) ' else '' end
        || case when total_amount is null then 'total_amount ' else '' end
        || case when total_amount is null then 'total_amount ' else '' end
        || case when cast(null as numeric) is null then 'cast(null as numeric) ' else '' end
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_appointments__appointments') }}
where adjustment_amount is null
   or cast(null as numeric) is null
   or total_amount is null
   or total_amount is null
   or cast(null as numeric) is null





