{{
    config(
        materialized='table',
        tags=['marts', 'leaderboards', 'marketing', 'promo', 'weekly']
    )
}}

/*
    Leaderboard: Top Promo Codes Weekly

    Ranks encounters with discounts by their discount impact weekly.
    Uses the discount_amount field from encounters as proxy for promo usage.

    Grain: One row per encounter source per week (proxy for promo channel)
*/

with encounters as (
    select * from {{ ref('stg_appointments__appointments') }}
    where 1=1 -- status filter removed
      and discount_amount > 0
),

weekly_promos as (
    select
        channel as promo_channel,
        date_trunc('week', created_at) as week_start,
        count(*) as encounters_with_discount,
        sum(discount_amount) as total_discount_given,
        sum(total_amount) as total_encounter_value,
        avg(discount_amount) as avg_discount,
        avg(total_amount) as avg_encounter_value,
        count(distinct customer_id) as unique_patients
    from encounters
    group by channel, date_trunc('week', created_at)
),

final as (
    select
        promo_channel,
        week_start,
        encounters_with_discount,
        round(total_discount_given, 2) as total_discount_given,
        round(total_encounter_value, 2) as total_encounter_value,
        round(avg_discount, 2) as avg_discount,
        round(avg_encounter_value, 2) as avg_encounter_value,
        unique_patients,
        round({{ safe_divide('total_discount_given', 'total_encounter_value') }} * 100, 2) as discount_rate_pct,
        round({{ safe_divide('total_encounter_value - total_discount_given', 'encounters_with_discount') }}, 2) as net_revenue_per_encounter,

        row_number() over (partition by week_start order by encounters_with_discount desc) as rank_by_usage,
        row_number() over (partition by week_start order by total_encounter_value desc) as rank_by_revenue,

        current_timestamp as dbt_updated_at

    from weekly_promos
)

select * from final

