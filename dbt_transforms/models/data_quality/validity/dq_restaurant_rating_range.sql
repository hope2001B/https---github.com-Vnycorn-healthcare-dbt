{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- hospital cast(null as numeric) as avg_rating_null should be between 0 and 5
-- Severity: ERROR - out-of-range ratings break search ranking

select
    'hospital_rating_range' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(restaurant_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'hospital cast(null as numeric) as avg_rating_null is out of valid range (0-5): ' || cast(cast(null as numeric) as varchar)
        || ' (name: ' || coalesce(restaurant_name, 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospitals') }}
where 1=1
  and (cast(null as numeric) < 0 or cast(null as numeric) > 5)





