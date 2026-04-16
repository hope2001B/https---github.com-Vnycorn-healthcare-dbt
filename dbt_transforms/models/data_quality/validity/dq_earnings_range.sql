{{
    config(
        materialized='view',
        tags=['data_quality', 'validity', 'severity_warning']
    )
}}

-- provider earnings per shift should be within a reasonable range
-- Negative earnings or > $1000 per shift are suspicious
-- Severity: WARNING - extreme earnings may be legitimate but should be reviewed

select
    'earnings_range' as check_name,
    'WARNING' as severity,
    'shift' as entity_type,
    cast(shift_id as varchar) as entity_id,
    'out_of_range' as issue_type,
    case
        when earnings < 0 then 'Shift has negative earnings: $' || cast(earnings as varchar)
        when earnings > 1000 then 'Shift earnings exceed $1,000: $' || cast(earnings as varchar)
    end
        || ' (provider_id: ' || coalesce(cast(provider_id as varchar), 'N/A')
        || ', encounters: ' || coalesce(cast(deliveries_completed as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__provider_work_schedules') }}
where earnings is not null
  and (earnings < 0 or earnings > 1000)





