{{
    config(
        materialized='view',
        tags=['intermediate', 'aggregation', 'encounters', 'weekly']
    )
}}

/*
    Weekly encounter Aggregation

    Aggregates encounter metrics into ISO week summaries for trend analysis
    and weekly operations reporting. Includes performance benchmarks and
    efficiency metrics.

    Grain: One row per ISO week
*/

with encounters as (
    select * from {{ ref('stg_appointments__appointments') }}
),

weekly_encounters as (
    select
        date_trunc('week', created_at)::date as week_start_date,
        date_trunc('week', created_at)::date + interval '6 days' as week_end_date,
        extract(isoyear from created_at) as iso_year,
        extract(week from created_at) as iso_week_number,

        -- Volume metrics
        count(distinct appointment_id) as total_orders,
        count(distinct provider_id) as unique_providers,
        count(distinct appointment_id) as unique_encounters,

        -- Status breakdown
        count(distinct case when status = 'completed' then appointment_id end) as completed_encounters,
        count(distinct case when status = 'cancelled' then appointment_id end) as cancelled_encounters,

        -- Duration metrics
        avg(case when status = 'completed' then actual_duration_minutes end) as avg_actual_duration_minutes,
        avg(case when status = 'completed' then estimated_duration_minutes end) as avg_estimated_duration_minutes,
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

        -- On-time metrics
        count(distinct case
            when status = 'completed'
                and actual_duration_minutes <= estimated_duration_minutes
            then appointment_id
        end) as on_time_encounters,

        -- Rates
        {{ safe_divide_pct(
            'count(distinct case when status = \'completed\' and actual_duration_minutes <= estimated_duration_minutes then appointment_id end)',
            'count(distinct case when status = \'completed\' then appointment_id end)'
        ) }} as on_time_rate_pct,
        {{ safe_divide_pct(
            'count(distinct case when status = \'completed\' then appointment_id end)',
            'count(distinct appointment_id)'
        ) }} as completion_rate_pct,

        -- Daily averages within the week
        {{ safe_divide('count(distinct appointment_id)', 'count(distinct date(created_at))') }} as avg_daily_encounters,

        -- provider utilization
        {{ safe_divide('count(distinct appointment_id)', 'count(distinct provider_id)') }} as avg_encounters_per_provider,

        -- Active days
        count(distinct date(created_at)) as active_days

    from encounters
    group by
        date_trunc('week', created_at)::date,
        extract(isoyear from created_at),
        extract(week from created_at)
),

final as (
    select
        {{ surrogate_key(['week_start_date']) }} as weekly_encounters_key,
        week_start_date,
        week_end_date,
        iso_year,
        iso_week_number,

        -- Volume
        total_orders,
        unique_providers,
        unique_encounters,

        -- Status
        completed_encounters,
        cancelled_encounters,

        -- Duration
        round(avg_actual_duration_minutes, 2) as avg_actual_duration_minutes,
        round(avg_estimated_duration_minutes, 2) as avg_estimated_duration_minutes,
        round(median_actual_duration_minutes, 2) as median_actual_duration_minutes,
        round(p90_actual_duration_minutes, 2) as p90_actual_duration_minutes,
        round(avg_duration_variance_minutes, 2) as avg_duration_variance_minutes,

        -- Distance
        round(avg_distance_miles, 2) as avg_distance_miles,
        round(total_distance_miles, 2) as total_distance_miles,

        -- On-time
        on_time_encounters,
        on_time_rate_pct,
        completion_rate_pct,

        -- Averages
        round(avg_daily_encounters, 2) as avg_daily_encounters,
        round(avg_encounters_per_provider, 2) as avg_encounters_per_provider,

        -- Activity
        active_days

    from weekly_encounters
)

select * from final

