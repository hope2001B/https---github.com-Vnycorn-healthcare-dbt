
  
  create view "healthcare"."dev_intermediate"."int_agg__providers_daily__dbt_tmp" as (
    

/*
    Daily provider Performance Aggregation

    Aggregates provider-level encounter metrics on a daily grain including
    encounter counts, duration performance, distance covered, earnings, and
    on-time rates. Used for provider performance dashboards and fleet management.

    Grain: One row per provider per day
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

daily_provider_encounters as (
    select
        date(d.created_at) as activity_date,
        d.provider_id,

        -- encounter volume
        count(distinct d.appointment_id) as total_orders,
        count(distinct case when d.status = 'completed' then d.appointment_id end) as completed_encounters,
        count(distinct case when d.status = 'cancelled' then d.appointment_id end) as cancelled_encounters,

        -- Duration metrics (completed only)
        avg(case when d.status = 'completed' then d.actual_duration_minutes end) as avg_encounter_duration_minutes,
        min(case when d.status = 'completed' then d.actual_duration_minutes end) as min_encounter_duration_minutes,
        max(case when d.status = 'completed' then d.actual_duration_minutes end) as max_encounter_duration_minutes,
        sum(case when d.status = 'completed' then d.actual_duration_minutes else 0 end) as total_active_minutes,

        -- Distance
        sum(case when d.status = 'completed' then d.distance_miles else 0 end) as total_distance_miles,
        avg(case when d.status = 'completed' then d.distance_miles end) as avg_distance_miles,

        -- Speed
        


    CASE
        WHEN sum(case when d.status = 'completed' then d.actual_duration_minutes end) / 60.0 IS NULL OR sum(case when d.status = 'completed' then d.actual_duration_minutes end) / 60.0 = 0
        THEN 0
        ELSE CAST(sum(case when d.status = 'completed' then d.distance_miles end) AS DOUBLE) / CAST(sum(case when d.status = 'completed' then d.actual_duration_minutes end) / 60.0 AS DOUBLE)
    END

 as avg_speed_mph,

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

        -- Completion rate
        


    ROUND(
        CASE
            WHEN count(distinct d.appointment_id) IS NULL OR count(distinct d.appointment_id) = 0
            THEN 0
            ELSE (CAST(count(distinct case when d.status = 'completed' then d.appointment_id end) AS DOUBLE) / CAST(count(distinct d.appointment_id) AS DOUBLE)) * 100
        END,
        2
    )

 as completion_rate_pct

    from encounters d
    group by date(d.created_at), d.provider_id
),

daily_provider_earnings as (
    select
        date(o.appointment_at) as activity_date,
        o.provider_id,
        coalesce(sum(cast(null as numeric)), 0) as total_tips_earned,
        coalesce(sum(o.total_amount), 0) as total_encounter_fee_value,
        count(distinct o.appointment_id) as encounters_handled
    from encounters o
    where o.provider_id is not null
    group by date(o.appointment_at), o.provider_id
),

final as (
    select
        


    MD5(
        COALESCE(CAST(ddd.activity_date AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(ddd.provider_id AS VARCHAR), '_NULL_')
    )

 as daily_provider_key,
        ddd.activity_date,
        extract(year from ddd.activity_date) as activity_year,
        extract(month from ddd.activity_date) as activity_month,
        extract(dow from ddd.activity_date) as day_of_week,
        dayname(ddd.activity_date) as day_name,

        -- provider info
        ddd.provider_id,
        dr.first_name as provider_first_name,
        dr.last_name as provider_last_name,
        dr.provider_type,
        dr.is_active as provider_status,
        cast(null as numeric) as provider_rating,

        -- encounter volume
        ddd.total_orders,
        ddd.completed_encounters,
        ddd.cancelled_encounters,

        -- Duration
        round(ddd.avg_encounter_duration_minutes, 2) as avg_encounter_duration_minutes,
        round(ddd.min_encounter_duration_minutes, 2) as min_encounter_duration_minutes,
        round(ddd.max_encounter_duration_minutes, 2) as max_encounter_duration_minutes,
        round(ddd.total_active_minutes, 2) as total_active_minutes,

        -- Distance
        round(ddd.total_distance_miles, 2) as total_distance_miles,
        round(ddd.avg_distance_miles, 2) as avg_distance_miles,
        round(ddd.avg_speed_mph, 2) as avg_speed_mph,

        -- On-time
        ddd.on_time_encounters,
        ddd.on_time_rate_pct,
        ddd.completion_rate_pct,

        -- Earnings
        coalesce(dde.total_tips_earned, 0) as total_tips_earned,
        coalesce(dde.total_encounter_fee_value, 0) as total_encounter_fee_value,
        coalesce(dde.encounters_handled, 0) as encounters_handled,
        


    CASE
        WHEN ddd.completed_encounters IS NULL OR ddd.completed_encounters = 0
        THEN 0
        ELSE CAST(coalesce(dde.total_tips_earned, 0) AS DOUBLE) / CAST(ddd.completed_encounters AS DOUBLE)
    END

 as avg_tip_per_encounter

    from daily_provider_encounters ddd
    left join providers dr
        on ddd.provider_id = dr.provider_id
    left join daily_provider_earnings dde
        on ddd.activity_date = dde.activity_date
        and ddd.provider_id = dde.provider_id
)

select * from final
  );
