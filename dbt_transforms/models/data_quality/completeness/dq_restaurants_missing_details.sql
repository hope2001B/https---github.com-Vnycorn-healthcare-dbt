{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_error']
    )
}}

-- hospitals without name or type cannot be properly listed or categorized
-- Severity: ERROR - essential for marketplace display

select
    'hospitals_missing_details' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(restaurant_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'hospital is missing core details - '
        || case when restaurant_name is null then 'restaurant_name ' else '' end
        || case when restaurant_type is null then 'restaurant_type ' else '' end
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospitals') }}
where restaurant_name is null
   or restaurant_type is null





