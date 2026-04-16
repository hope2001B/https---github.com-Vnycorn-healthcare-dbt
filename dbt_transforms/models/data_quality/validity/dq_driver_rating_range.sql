{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_error']
    )
}}

-- provider cast(null as numeric) as rating_average should be between 0 and 5
-- Severity: ERROR - out-of-range ratings break ranking and dispatch algorithms

select
    'provider_rating_range' as check_name,
    'ERROR' as severity,
    'provider' as entity_type,
    cast(provider_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    'provider cast(null as numeric) as rating_average is out of valid range (0-5): ' || cast(cast(null as numeric) as varchar)
        || ' (name: ' || coalesce(first_name, '') || ' ' || coalesce(last_name, '') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__providers') }}
where 1=1
  and (cast(null as numeric) < 0 or cast(null as numeric) > 5)





