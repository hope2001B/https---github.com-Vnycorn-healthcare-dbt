
  
  create view "healthcare"."dev_intermediate"."int_agg__referrals_daily__dbt_tmp" as (
    

/*
    Daily encounter Aggregation

    Aggregates encounter performance metrics on a daily grain including volume,
    duration analysis, distance metrics, and on-time encounter rates. Core model
    for operations dashboards and SLA monitoring.

    Grain: One row per day
*/

with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

daily_encounters as (
    select
        date(created_at) as encounter_date,

        -- Volume metrics
        count(distinct appointment_id) as total_orders,
        count(distinct provider_id) as unique_providers,
        count(distinct appointment_id) as unique_encounters,

        -- Status breakdown
        count(distinct case when status = 'completed' then appointment_id end) as completed_encounters,
        count(distinct case when status = 'cancelled' then appointment_id end) as cancelled_encounters,
        count(distinct case when status = 'in_transit' then appointment_id end) as in_transit_encounters,
        count(distinct case when status = 'assigned' then appointment_id end) as assigned_encounters,

        -- Duration metrics (completed encounters only)
        avg(case when status = 'completed' then actual_duration_minutes end) as avg_actual_duration_minutes,
        avg(case when status = 'completed' then estimated_duration_minutes end) as avg_estimated_duration_minutes,
        min(case when status = 'completed' then actual_duration_minutes end) as min_actual_duration_minutes,
        max(case when status = 'completed' then actual_duration_minutes end) as max_actual_duration_minutes,
        percentile_cont(0.5) within group (order by case when status = 'completed' then actual_duration_minutes end) as median_actual_duration_minutes,
        percentile_cont(0.9) within group (order by case when status = 'completed' then actual_duration_minutes end) as p90_actual_duration_minutes,

        -- Duration variance
        avg(case
            when status = 'completed' and actual_duration_minutes is not null and estimated_duration_minutes is not null
            then actual_duration_minutes - estimated_duration_minutes
        end) as avg_duration_variance_minutes,

        -- Distance metrics
        avg(case when status = 'completed' then distance_miles end) as avg_distance_miles,
        sum(case when status = 'completed' then distance_miles else 0 end) as total_distance_miles,
        min(case when status = 'completed' then distance_miles end) as min_distance_miles,
        max(case when status = 'completed' then distance_miles end) as max_distance_miles,

        -- Speed metrics
        


    CASE
        WHEN sum(case when status = 'completed' then actual_duration_minutes end) / 60.0 IS NULL OR sum(case when status = 'completed' then actual_duration_minutes end) / 60.0 = 0
        THEN 0
        ELSE CAST(sum(case when status = 'completed' then distance_miles end) AS DOUBLE) / CAST(sum(case when status = 'completed' then actual_duration_minutes end) / 60.0 AS DOUBLE)
    END

 as avg_speed_mph,

        -- On-time metrics
        count(distinct case
            when status = 'completed'
                and actual_duration_minutes <= estimated_duration_minutes
            then appointment_id
        end) as on_time_encounters,
        count(distinct case
            when status = 'completed'
                and actual_duration_minutes <= estimated_duration_minutes + 5
            then appointment_id
        end) as on_time_with_buffer_encounters,
        count(distinct case
            when status = 'completed'
                and actual_duration_minutes > estimated_duration_minutes + 15
            then appointment_id
        end) as severely_late_encounters,

        -- On-time rates
        


    ROUND(
        CASE
            WHEN count(distinct case when status = 'completed' then appointment_id end) IS NULL OR count(distinct case when status = 'completed' then appointment_id end) = 0
            THEN 0
            ELSE (CAST(count(distinct case when status = 'completed' and actual_duration_minutes <= estimated_duration_minutes then appointment_id end) AS DOUBLE) / CAST(count(distinct case when status = 'completed' then appointment_id end) AS DOUBLE)) * 100
        END,
        2
    )

 as on_time_rate_pct,
        


    ROUND(
        CASE
            WHEN count(distinct case when status = 'completed' then appointment_id end) IS NULL OR count(distinct case when status = 'completed' then appointment_id end) = 0
            THEN 0
            ELSE (CAST(count(distinct case when status = 'completed' and actual_duration_minutes <= estimated_duration_minutes + 5 then appointment_id end) AS DOUBLE) / CAST(count(distinct case when status = 'completed' then appointment_id end) AS DOUBLE)) * 100
        END,
        2
    )

 as on_time_with_buffer_rate_pct,

        -- Completion rate
        


    ROUND(
        CASE
            WHEN count(distinct appointment_id) IS NULL OR count(distinct appointment_id) = 0
            THEN 0
            ELSE (CAST(count(distinct case when status = 'completed' then appointment_id end) AS DOUBLE) / CAST(count(distinct appointment_id) AS DOUBLE)) * 100
        END,
        2
    )

 as completion_rate_pct,

        -- Transit time analysis (pickup to dropoff)
        avg(case
            when appointment_at is not null and appointment_at is not null
            then date_diff('minute', appointment_at, appointment_at)
        end) as avg_transit_time_minutes

    from encounters
    group by date(created_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(encounter_date AS VARCHAR), '_NULL_')
    )

 as daily_encounters_key,
        encounter_date,
        extract(year from encounter_date) as encounter_year,
        extract(month from encounter_date) as encounter_month,
        extract(dow from encounter_date) as day_of_week,
        dayname(encounter_date) as day_name,

        -- Volume
        total_orders,
        unique_providers,
        unique_encounters,

        -- Status
        completed_encounters,
        cancelled_encounters,
        in_transit_encounters,
        assigned_encounters,

        -- Duration
        round(avg_actual_duration_minutes, 2) as avg_actual_duration_minutes,
        round(avg_estimated_duration_minutes, 2) as avg_estimated_duration_minutes,
        round(min_actual_duration_minutes, 2) as min_actual_duration_minutes,
        round(max_actual_duration_minutes, 2) as max_actual_duration_minutes,
        round(median_actual_duration_minutes, 2) as median_actual_duration_minutes,
        round(p90_actual_duration_minutes, 2) as p90_actual_duration_minutes,
        round(avg_duration_variance_minutes, 2) as avg_duration_variance_minutes,

        -- Distance
        round(avg_distance_miles, 2) as avg_distance_miles,
        round(total_distance_miles, 2) as total_distance_miles,
        round(min_distance_miles, 2) as min_distance_miles,
        round(max_distance_miles, 2) as max_distance_miles,
        round(avg_speed_mph, 2) as avg_speed_mph,

        -- On-time
        on_time_encounters,
        on_time_with_buffer_encounters,
        severely_late_encounters,
        on_time_rate_pct,
        on_time_with_buffer_rate_pct,

        -- Rates
        completion_rate_pct,

        -- Transit
        round(avg_transit_time_minutes, 2) as avg_transit_time_minutes

    from daily_encounters
)

select * from final
  );
