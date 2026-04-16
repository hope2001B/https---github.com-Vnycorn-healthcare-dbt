
  
  create view "healthcare"."dev_intermediate"."int_providers__availability_patterns__dbt_tmp" as (
    

/*
    Provider Availability Patterns

    Analyzes provider availability, online hours, active hours,
    and idle time patterns. Determines peak-hour coverage and capacity
    utilization to support workforce planning.

    Grain: One row per provider
*/

with providers as (
    select provider_id, is_active as provider_status, created_at as provider_created_at
    from "healthcare"."dev_staging"."stg_provider__providers"
),

performance as (
    select * from "healthcare"."dev_staging"."stg_provider__provider_performance"
),

shifts as (
    select * from "healthcare"."dev_staging"."stg_provider__provider_work_schedules"
),

encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

-- Aggregate performance periods for online/active hours
hours_metrics as (
    select
        provider_id,                                                          -- fixed: was GROUP BY appointment_id
        sum(coalesce(online_hours, 0))      as total_online_hours,
        sum(coalesce(active_hours, 0))      as total_active_hours,
        count(*)                            as total_performance_periods,
        avg(coalesce(online_hours, 0))      as avg_online_hours_per_period,
        avg(coalesce(active_hours, 0))      as avg_active_hours_per_period,
        min(period_start)                   as first_performance_period,
        max(period_end)                     as last_performance_period
    from performance
    group by provider_id                                                      -- fixed: was appointment_id
),

-- Shift-based availability patterns
shift_availability as (
    select
        provider_id,                                                          -- fixed: was GROUP BY appointment_id
        count(*)                                        as total_scheduled_shifts,
        count(case when actual_start is not null then 1 end) as shifts_started,
        count(case when actual_end   is not null then 1 end) as shifts_finished,
        sum(epoch(scheduled_end - scheduled_start) / 3600.0) as total_scheduled_hours,
        sum(
            case when actual_start is not null and actual_end is not null
                then epoch(actual_end - actual_start) / 3600.0
                else 0
            end
        ) as total_worked_hours
    from shifts
    group by provider_id                                                      -- fixed: was appointment_id
),

-- Peak hour coverage: how often does the provider work during peak hours
peak_hour_shifts as (
    select
        provider_id,                                                          -- fixed: was GROUP BY appointment_id
        -- Lunch peak (11-14) — hardcoded: analysis_windows var not defined in dbt_project.yml
        count(case when extract(hour from scheduled_start) between 11 and 14 then 1 end) as lunch_peak_shifts,
        -- Dinner peak (18-21)
        count(case when extract(hour from scheduled_start) between 18 and 21 then 1 end) as dinner_peak_shifts,
        count(*) as total_shifts_for_peak
    from shifts
    where status in ('completed', 'in_progress')
    group by provider_id                                                      -- fixed: was appointment_id
),

-- Encounter hour distribution
encounter_hours as (
    select
        provider_id,
        extract(hour from created_at) as encounter_hour,
        count(*) as encounters_in_hour
    from encounters
    where provider_id is not null
    group by provider_id, extract(hour from created_at)                      -- fixed: was GROUP BY appointment_id
),

-- Peak encounter hour per provider
peak_encounter_hour as (
    select
        provider_id,
        encounter_hour as most_active_hour,
        encounters_in_hour as most_active_hour_encounters
    from encounter_hours
    qualify row_number() over (partition by provider_id order by encounters_in_hour desc) = 1
),

-- Weekly consistency: how many distinct weeks had shifts
weekly_consistency as (
    select
        provider_id,                                                          -- fixed: was GROUP BY appointment_id
        count(distinct date_trunc('week', shift_date)) as weeks_with_shifts,
        min(shift_date) as first_shift_date,
        max(shift_date) as last_shift_date
    from shifts
    where status in ('completed', 'in_progress')
    group by provider_id                                                      -- fixed: was appointment_id
),

-- Recent 30-day availability
recent_availability as (
    select
        provider_id,                                                          -- fixed: was GROUP BY appointment_id
        count(distinct shift_date) as recent_days_worked,
        sum(
            case when actual_start is not null and actual_end is not null
                then epoch(actual_end - actual_start) / 3600.0
                else 0
            end
        ) as recent_hours_worked,
        sum(coalesce(deliveries_completed, 0)) as recent_encounters
    from shifts
    where shift_date >= current_date - interval '30' day
    group by provider_id                                                      -- fixed: was appointment_id
),

final as (
    select
        d.provider_id,
        


    MD5(
        COALESCE(CAST(d.provider_id AS VARCHAR), '_NULL_')
    )

 as provider_key,
        d.provider_status,

        -- Online and active hours (from performance records)
        round(coalesce(hm.total_online_hours, 0), 2)                                    as total_online_hours,
        round(coalesce(hm.total_active_hours, 0), 2)                                    as total_active_hours,
        round(coalesce(hm.total_online_hours, 0) - coalesce(hm.total_active_hours, 0), 2) as total_idle_hours,
        


    CASE
        WHEN hm.total_online_hours IS NULL OR hm.total_online_hours = 0
        THEN 0
        ELSE CAST(hm.total_active_hours AS DOUBLE) / CAST(hm.total_online_hours AS DOUBLE)
    END

             as active_utilization_rate,
        round(coalesce(hm.avg_online_hours_per_period, 0), 2)                           as avg_online_hours_per_period,
        round(coalesce(hm.avg_active_hours_per_period, 0), 2)                           as avg_active_hours_per_period,

        -- Shift availability
        coalesce(sa.total_scheduled_shifts, 0)                                          as total_scheduled_shifts,
        coalesce(sa.shifts_started, 0)                                                  as shifts_started,
        coalesce(sa.shifts_finished, 0)                                                 as shifts_finished,
        round(coalesce(sa.total_scheduled_hours, 0), 2)                                 as total_scheduled_hours,
        round(coalesce(sa.total_worked_hours, 0), 2)                                    as total_worked_hours,
        


    CASE
        WHEN sa.total_scheduled_hours IS NULL OR sa.total_scheduled_hours = 0
        THEN 0
        ELSE CAST(sa.total_worked_hours AS DOUBLE) / CAST(sa.total_scheduled_hours AS DOUBLE)
    END

          as schedule_adherence_rate,

        -- Peak hour coverage
        coalesce(phs.lunch_peak_shifts, 0)                                              as lunch_peak_shifts,
        coalesce(phs.dinner_peak_shifts, 0)                                             as dinner_peak_shifts,
        coalesce(phs.lunch_peak_shifts, 0) + coalesce(phs.dinner_peak_shifts, 0)       as total_peak_shifts,
        


    CASE
        WHEN phs.total_shifts_for_peak IS NULL OR phs.total_shifts_for_peak = 0
        THEN 0
        ELSE CAST(coalesce(phs.lunch_peak_shifts, 0) + coalesce(phs.dinner_peak_shifts, 0) AS DOUBLE) / CAST(phs.total_shifts_for_peak AS DOUBLE)
    END

                                                                            as peak_hour_coverage_rate,

        -- Most active encounter hour
        pdh.most_active_hour,
        coalesce(pdh.most_active_hour_encounters, 0)                                    as most_active_hour_encounters,

        -- Weekly consistency
        coalesce(wc.weeks_with_shifts, 0)                                               as weeks_with_shifts,
        date_diff('week', wc.first_shift_date, wc.last_shift_date) + 1                 as total_weeks_in_range,
        


    CASE
        WHEN date_diff('week', wc.first_shift_date, wc.last_shift_date) + 1 IS NULL OR date_diff('week', wc.first_shift_date, wc.last_shift_date) + 1 = 0
        THEN 0
        ELSE CAST(wc.weeks_with_shifts AS DOUBLE) / CAST(date_diff('week', wc.first_shift_date, wc.last_shift_date) + 1 AS DOUBLE)
    END

                                                                            as weekly_consistency_rate,

        -- Recent 30-day availability
        coalesce(ra.recent_days_worked, 0)                                              as recent_days_worked,
        round(coalesce(ra.recent_hours_worked, 0), 2)                                   as recent_hours_worked,
        coalesce(ra.recent_encounters, 0)                                               as recent_encounters,
        round(


    CASE
        WHEN 30 IS NULL OR 30 = 0
        THEN 0
        ELSE CAST(ra.recent_hours_worked AS DOUBLE) / CAST(30 AS DOUBLE)
    END

, 2)                    as recent_avg_daily_hours,

        -- Availability classification
        case
            when coalesce(ra.recent_days_worked, 0) = 0  then 'inactive'
            when coalesce(ra.recent_days_worked, 0) >= 25 then 'full_time'
            when coalesce(ra.recent_days_worked, 0) >= 15 then 'regular_part_time'
            when coalesce(ra.recent_days_worked, 0) >= 5  then 'occasional'
            else 'rare'
        end as availability_classification,

        -- Tenure
        date_diff('day', d.provider_created_at, current_date) as days_since_signup,
        hm.first_performance_period,
        hm.last_performance_period

    from providers d
    left join hours_metrics      hm  on d.provider_id = hm.provider_id
    left join shift_availability sa  on d.provider_id = sa.provider_id
    left join peak_hour_shifts   phs on d.provider_id = phs.provider_id
    left join peak_encounter_hour pdh on d.provider_id = pdh.provider_id
    left join weekly_consistency wc  on d.provider_id = wc.provider_id
    left join recent_availability ra on d.provider_id = ra.provider_id
)

select * from final
  );
