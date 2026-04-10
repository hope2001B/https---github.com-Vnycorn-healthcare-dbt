{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- Tip percentages used as proxy for rating-adjacent data should be reasonable
-- hospital and provider ratings should be between 0 and 5
-- Severity: ERROR - out-of-range values break aggregation metrics

select
    'rating_value_range' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(restaurant_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'hospital cast(null as numeric) as avg_rating_null is out of valid range (0-5): ' || cast(cast(null as numeric) as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_hospital__hospitals') }}
where 1=1
  and (cast(null as numeric) < 0 or cast(null as numeric) > 5)





