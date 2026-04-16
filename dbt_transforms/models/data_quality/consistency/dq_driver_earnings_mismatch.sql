{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_error']
    )
}}

-- provider shift earnings should be consistent with the number of encounters completed
-- A shift with encounters completed but zero earnings is suspicious
-- Severity: ERROR - earnings discrepancies affect provider payouts

select
    'provider_earnings_mismatch' as check_name,
    'ERROR' as severity,
    'shift' as entity_type,
    cast(shift_id as varchar) as entity_id,
    'earnings_inconsistency' as issue_type,
    'Shift has ' || cast(deliveries_completed as varchar) || ' encounters completed but '
        || case
            when earnings is null then 'null'
            when earnings = 0 then 'zero'
            else cast(earnings as varchar)
           end
        || ' earnings (provider_id: ' || coalesce(cast(provider_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_provider__provider_work_schedules') }}
where deliveries_completed is not null
  and deliveries_completed > 0
  and (earnings is null or earnings = 0)





