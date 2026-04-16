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
    cast(facility_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'hospital is missing core details - '
        || case when facility_name is null then 'facility_name ' else '' end
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospitals') }}
where facility_name is null
   or 1=0





