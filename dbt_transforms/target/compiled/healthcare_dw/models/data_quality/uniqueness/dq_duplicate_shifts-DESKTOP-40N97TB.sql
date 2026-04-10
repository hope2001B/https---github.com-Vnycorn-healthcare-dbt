

-- Duplicate shifts for the same provider on the same date with same scheduled times
-- Severity: ERROR - duplicate shifts cause double-counting of hours

with duplicates as (
    select
        driver_id,
        shift_date,
        scheduled_start,
        scheduled_end,
        count(*) as duplicate_count,
        string_agg(cast(shift_id as varchar), ', ') as shift_ids
    from "food_delivery"."dev_staging"."stg_provider__provider_work_schedules"
    where driver_id is not null
    group by driver_id, shift_date, scheduled_start, scheduled_end
    having count(*) > 1
)

select
    'duplicate_shifts' as check_name,
    'ERROR' as severity,
    'provider' as entity_type,
    cast(driver_id as varchar) as entity_id,
    'duplicate_composite_key',
    'provider has ' || cast(duplicate_count as varchar)
        || ' duplicate shifts on ' || cast(shift_date as varchar)
        || ' (' || cast(scheduled_start as varchar) || ' - ' || cast(scheduled_end as varchar)
        || '). Shift IDs: ' || shift_ids
    as issue_details,
    current_timestamp as checked_at

from duplicates