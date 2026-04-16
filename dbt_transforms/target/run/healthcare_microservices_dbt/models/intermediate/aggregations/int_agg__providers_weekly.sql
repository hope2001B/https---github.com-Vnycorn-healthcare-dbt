
  
  create view "healthcare"."dev_intermediate"."int_agg__providers_weekly__dbt_tmp" as (
    

/*
    Weekly provider Aggregation

    Weekly rollup of provider performance metrics for fleet management reporting.
    Includes encounter volumes, efficiency, earnings, and reliability scores.

    Grain: One row per provider per ISO week
*/

with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

encounters_joined as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

providers as (
    select * from "healthcare"."dev_staging"."stg_provider__providers"
),

weekly_provider_encounters as (
    select
        date_trunc('week', d.created_at)::date as week_start_date,
        extract(isoyear from d.created_at) as iso_year,
        extract(week from d.created_at) as iso_week_number,
        d.provider_id,

        -- encounter volume
        count(distinct d.appointment_id) as total_orders,
        count(distinct case when d.status = 'completed' then d.appointment_id end) as completed_encounters,
        count(distinct case when d.status = 'cancelled' then d.appointment_id end) as cancelled_encounters,

        -- Duration metrics
        avg(case when d.status = 'completed' then d.actual_duration_minutes end) as avg_encounter_duration_minutes,
        sum(case when d.status = 'completed' then d.actual_duration_minutes else 0 end) as total_active_minutes,
        percentile_cont(0.5) within group (order by case when d.status = 'completed' then d.actual_duration_minutes end) as median_encounter_duration_minutes,

        -- Distance
        sum(case when d.status = 'completed' then d.distance_miles else 0 end) as total_distance_miles,
        avg(case when d.status = 'completed' then d.distance_miles end) as avg_distance_miles,

        -- On-time performance
        count(distinct case
            when d.status = 'completed'
                and d.actual_duration_minutes <= d.estimated_duration_minutes
            then d.appointment_id
        end) as on_time_encounters,

        


    ROUND(
        CASE
            WHEN count(distinct case when d.status = 'completed' then d.appointment_id end) IS NULL OR count(distinct case when d.status = 'completed' then d.appointment_id end) = 0
            THEN 0
            ELSE (CAST(count(distinct case when d.status = 'completed' and d.actual_duration_minutes <= d.estimated_duration_minutes then d.appointment_id end) AS DOUBLE) / CAST(count(distinct case when d.status = 'completed' then d.appointment_id end) AS DOUBLE)) * 100
        END,
        2
    )

 as on_time_rate_pct,

        


    ROUND(
        CASE
            WHEN count(distinct d.appointment_id) IS NULL OR count(distinct d.appointment_id) = 0
            THEN 0
            ELSE (CAST(count(distinct case when d.status = 'completed' then d.appointment_id end) AS DOUBLE) / CAST(count(distinct d.appointment_id) AS DOUBLE)) * 100
        END,
        2
    )

 as completion_rate_pct,

        -- Daily averages
        


    CASE
        WHEN count(distinct date(d.created_at)) IS NULL OR count(distinct date(d.created_at)) = 0
        THEN 0
        ELSE CAST(count(distinct d.appointment_id) AS DOUBLE) / CAST(count(distinct date(d.created_at)) AS DOUBLE)
    END

 as avg_daily_encounters,

        -- Active days
        count(distinct date(d.created_at)) as active_days

    from encounters d
    group by
        date_trunc('week', d.created_at)::date,
        extract(isoyear from d.created_at),
        extract(week from d.created_at),
        d.provider_id
),

weekly_provider_earnings as (
    select
        date_trunc('week', o.appointment_at)::date as week_start_date,
        o.provider_id,
        coalesce(sum(cast(null as numeric)), 0) as total_tips_earned,
        coalesce(sum(o.total_amount), 0) as total_encounter_fee_value
    from encounters o
    where o.provider_id is not null
    group by date_trunc('week', o.appointment_at)::date, o.provider_id
),

final as (
    select
        


    MD5(
        COALESCE(CAST(wdd.week_start_date AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(wdd.provider_id AS VARCHAR), '_NULL_')
    )

 as weekly_provider_key,
        wdd.week_start_date,
        wdd.week_start_date + interval '6 days' as week_end_date,
        wdd.iso_year,
        wdd.iso_week_number,

        -- provider info
        wdd.provider_id,
        dr.first_name as provider_first_name,
        dr.last_name as provider_last_name,
        dr.provider_type,
        dr.is_active as provider_status,
        cast(null as numeric) as provider_rating,

        -- encounter volume
        wdd.total_orders,
        wdd.completed_encounters,
        wdd.cancelled_encounters,

        -- Duration
        round(wdd.avg_encounter_duration_minutes, 2) as avg_encounter_duration_minutes,
        round(wdd.total_active_minutes, 2) as total_active_minutes,
        round(wdd.median_encounter_duration_minutes, 2) as median_encounter_duration_minutes,

        -- Distance
        round(wdd.total_distance_miles, 2) as total_distance_miles,
        round(wdd.avg_distance_miles, 2) as avg_distance_miles,

        -- On-time
        wdd.on_time_encounters,
        wdd.on_time_rate_pct,
        wdd.completion_rate_pct,

        -- Averages
        round(wdd.avg_daily_encounters, 2) as avg_daily_encounters,
        wdd.active_days,

        -- Earnings
        coalesce(wde.total_tips_earned, 0) as total_tips_earned,
        coalesce(wde.total_encounter_fee_value, 0) as total_encounter_fee_value,
        coalesce(wde.total_tips_earned, 0) + coalesce(wde.total_encounter_fee_value, 0) as total_estimated_earnings,
        


    CASE
        WHEN wdd.completed_encounters IS NULL OR wdd.completed_encounters = 0
        THEN 0
        ELSE CAST(coalesce(wde.total_tips_earned, 0) + coalesce(wde.total_encounter_fee_value, 0) AS DOUBLE) / CAST(wdd.completed_encounters AS DOUBLE)
    END

 as avg_earnings_per_encounter

    from weekly_provider_encounters wdd
    left join providers dr
        on wdd.provider_id = dr.provider_id
    left join weekly_provider_earnings wde
        on wdd.week_start_date = wde.week_start_date
        and wdd.provider_id = wde.provider_id
)

select * from final
  );
