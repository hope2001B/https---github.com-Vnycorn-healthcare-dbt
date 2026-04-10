

/*
    Monthly provider Performance Aggregation

    Aggregates provider performance at the monthly level for long-term
    performance tracking, retention analysis, and strategic planning.

    Grain: One row per provider per month
*/

with provider_daily as (
    select * from "food_delivery"."dev_marts"."agg_provider_daily"
),

performance as (
    select * from "food_delivery"."dev_staging"."stg_provider__provider_performance"
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(dd.driver_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(extract(year from dd.activity_date) as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(extract(month from dd.activity_date) as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as provider_monthly_sk,

        -- Keys
        dd.provider_sk,
        dd.driver_id,
        extract(year from dd.activity_date) as activity_year,
        extract(month from dd.activity_date) as activity_month,
        date_trunc('month', dd.activity_date) as month_start_date,

        -- provider attributes
        max(dd.provider_type) as provider_type,
        max(dd.provider_rating) as provider_rating,

        -- encounter volume
        sum(dd.total_encounters) as total_encounters,
        sum(dd.completed_encounters) as completed_encounters,
        sum(dd.cancelled_encounters) as cancelled_encounters,
        sum(dd.on_time_encounters) as on_time_encounters,

        -- Rates
        round(


    ROUND(
        CASE
            WHEN sum(dd.total_encounters) IS NULL OR sum(dd.total_encounters) = 0
            THEN 0
            ELSE (CAST(sum(dd.on_time_encounters) AS DOUBLE) / CAST(sum(dd.total_encounters) AS DOUBLE)) * 100
        END,
        2
    )

, 2) as on_time_rate_pct,
        round(


    ROUND(
        CASE
            WHEN sum(dd.total_encounters) IS NULL OR sum(dd.total_encounters) = 0
            THEN 0
            ELSE (CAST(sum(dd.completed_encounters) AS DOUBLE) / CAST(sum(dd.total_encounters) AS DOUBLE)) * 100
        END,
        2
    )

, 2) as completion_rate_pct,

        -- Timing
        round(avg(dd.avg_encounter_duration_minutes), 2) as avg_encounter_duration_minutes,

        -- Distance
        round(sum(dd.total_distance_km), 2) as total_distance_km,

        -- Shift metrics
        sum(dd.online_minutes) as total_online_minutes,
        round(sum(dd.online_minutes) / 60.0, 2) as total_online_hours,
        sum(dd.available_minutes) as total_available_minutes,
        count(distinct dd.activity_date) as active_days,

        -- Productivity
        round(


    CASE
        WHEN nullif(sum(dd.available_minutes), 0) IS NULL OR nullif(sum(dd.available_minutes), 0) = 0
        THEN 0
        ELSE CAST(sum(dd.total_encounters) * 60.0 AS DOUBLE) / CAST(nullif(sum(dd.available_minutes), 0) AS DOUBLE)
    END

, 2) as encounters_per_hour,

        -- Earnings
        round(sum(dd.total_earnings), 2) as total_earnings,
        round(


    CASE
        WHEN nullif(sum(dd.online_minutes), 0) / 60.0 IS NULL OR nullif(sum(dd.online_minutes), 0) / 60.0 = 0
        THEN 0
        ELSE CAST(sum(dd.total_earnings) AS DOUBLE) / CAST(nullif(sum(dd.online_minutes), 0) / 60.0 AS DOUBLE)
    END

, 2) as earnings_per_hour,
        round(


    CASE
        WHEN nullif(sum(dd.total_encounters), 0) IS NULL OR nullif(sum(dd.total_encounters), 0) = 0
        THEN 0
        ELSE CAST(sum(dd.total_earnings) AS DOUBLE) / CAST(nullif(sum(dd.total_encounters), 0) AS DOUBLE)
    END

, 2) as earnings_per_encounter,

        -- Financial
        round(sum(dd.total_encounter_value), 2) as total_encounter_value,

        -- Performance tier based on monthly encounters
        case
            when sum(dd.total_encounters) >= 200 then 'platinum'
            when sum(dd.total_encounters) >= 100 then 'gold'
            when sum(dd.total_encounters) >= 50 then 'silver'
            else 'bronze'
        end as performance_tier,

        -- Metadata
        current_timestamp as dbt_updated_at

    from provider_daily dd
    left join performance p
        on dd.driver_id = null::varchar
        and dd.activity_date >= p.period_start
        and dd.activity_date <= p.period_end
    group by
        dd.provider_sk,
        dd.driver_id,
        extract(year from dd.activity_date),
        extract(month from dd.activity_date),
        date_trunc('month', dd.activity_date)
)

select * from final