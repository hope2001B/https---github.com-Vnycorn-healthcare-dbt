

/*
    Weekly provider Performance Aggregation

    Aggregates provider performance at the weekly level for trend analysis,
    incentive calculations, and provider ranking.

    Grain: One row per provider per ISO week
*/

with provider_daily as (
    select * from "food_delivery"."dev_marts"."agg_provider_daily"
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(driver_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(extract(isoyear from activity_date) as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(extract(week from activity_date) as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as provider_weekly_sk,

        -- Keys
        provider_sk,
        driver_id,
        extract(isoyear from activity_date) as iso_year,
        extract(week from activity_date) as iso_week,
        min(activity_date) as week_start_date,
        max(activity_date) as week_end_date,

        -- provider attributes
        max(provider_type) as provider_type,
        max(provider_rating) as provider_rating,

        -- encounter volume
        sum(total_encounters) as total_encounters,
        sum(completed_encounters) as completed_encounters,
        sum(cancelled_encounters) as cancelled_encounters,
        sum(on_time_encounters) as on_time_encounters,

        -- Rates
        round(


    ROUND(
        CASE
            WHEN sum(total_encounters) IS NULL OR sum(total_encounters) = 0
            THEN 0
            ELSE (CAST(sum(on_time_encounters) AS DOUBLE) / CAST(sum(total_encounters) AS DOUBLE)) * 100
        END,
        2
    )

, 2) as on_time_rate_pct,
        round(


    ROUND(
        CASE
            WHEN sum(total_encounters) IS NULL OR sum(total_encounters) = 0
            THEN 0
            ELSE (CAST(sum(completed_encounters) AS DOUBLE) / CAST(sum(total_encounters) AS DOUBLE)) * 100
        END,
        2
    )

, 2) as completion_rate_pct,

        -- Timing
        round(avg(avg_encounter_duration_minutes), 2) as avg_encounter_duration_minutes,

        -- Distance
        round(sum(total_distance_km), 2) as total_distance_km,
        round(avg(avg_distance_km), 2) as avg_distance_km,

        -- Shift metrics
        sum(online_minutes) as total_online_minutes,
        sum(break_minutes) as total_break_minutes,
        sum(available_minutes) as total_available_minutes,
        count(distinct activity_date) as active_days,

        -- Productivity
        round(


    CASE
        WHEN nullif(sum(available_minutes), 0) IS NULL OR nullif(sum(available_minutes), 0) = 0
        THEN 0
        ELSE CAST(sum(total_encounters) * 60.0 AS DOUBLE) / CAST(nullif(sum(available_minutes), 0) AS DOUBLE)
    END

, 2) as encounters_per_hour,

        -- Earnings
        round(sum(total_earnings), 2) as total_earnings,
        round(


    CASE
        WHEN nullif(sum(online_minutes), 0) / 60.0 IS NULL OR nullif(sum(online_minutes), 0) / 60.0 = 0
        THEN 0
        ELSE CAST(sum(total_earnings) AS DOUBLE) / CAST(nullif(sum(online_minutes), 0) / 60.0 AS DOUBLE)
    END

, 2) as earnings_per_hour,
        round(


    CASE
        WHEN nullif(sum(total_encounters), 0) IS NULL OR nullif(sum(total_encounters), 0) = 0
        THEN 0
        ELSE CAST(sum(total_earnings) AS DOUBLE) / CAST(nullif(sum(total_encounters), 0) AS DOUBLE)
    END

, 2) as earnings_per_encounter,

        -- Financial
        round(sum(total_encounter_value), 2) as total_encounter_value,
        round(avg(avg_encounter_value), 2) as avg_encounter_value,

        -- Metadata
        current_timestamp as dbt_updated_at

    from provider_daily
    group by
        provider_sk,
        driver_id,
        extract(isoyear from activity_date),
        extract(week from activity_date)
)

select * from final