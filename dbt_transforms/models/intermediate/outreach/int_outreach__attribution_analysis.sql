{{
    config(
        materialized='view',
        tags=['intermediate', 'marketing', 'attribution']
    )
}}

/*
    Attribution Analysis

    Combines channel attribution data with daily granularity to support
    multi-touch attribution analysis, ROAS trending, and channel mix
    optimization.

    Grain: One row per channel per date
*/

with channel_attribution as (
    select * from {{ ref('stg_outreach__channel_attribution') }}
),

channels as (
    select * from {{ ref('stg_outreach__outreach_channels') }}
),

-- Daily totals across all channels for share-of-spend calculations
daily_totals as (
    select
        date,
        sum(attributed_orders) as total_daily_encounters,
        sum(attributed_revenue) as total_daily_revenue,
        sum(attributed_new_customers) as total_daily_new_patients,
        sum(cost) as total_daily_cost
    from {{ ref('stg_outreach__channel_attribution') }}
    group by date
),

final as (
    select
        -- Identifiers
        {{ surrogate_key(['ca.attribution_id']) }} as attribution_key,
        ca.attribution_id,
        ca.channel_id,
        ca.date as attribution_date,

        -- Raw attribution metrics
        ca.attributed_orders,
        ca.attributed_revenue,
        ca.attributed_new_customers,
        ca.cost as channel_cost,
        ca.roas,

        -- Cost efficiency
        {{ safe_divide('ca.cost', 'ca.attributed_orders') }} as cost_per_encounter,
        {{ safe_divide('ca.cost', 'ca.attributed_new_customers') }} as cost_per_new_patient,
        {{ safe_divide('ca.attributed_revenue', 'ca.attributed_orders') }} as revenue_per_encounter,

        -- Profitability
        ca.attributed_revenue - ca.cost as net_contribution,
        {{ safe_divide_pct('ca.attributed_revenue - ca.cost', 'ca.cost') }} as net_margin_pct,

        -- Channel share of daily totals
        {{ safe_divide_pct('ca.attributed_orders', 'dt.total_daily_encounters') }} as encounter_share_pct,
        {{ safe_divide_pct('ca.attributed_revenue', 'dt.total_daily_revenue') }} as revenue_share_pct,
        {{ safe_divide_pct('ca.cost', 'dt.total_daily_cost') }} as cost_share_pct,
        {{ safe_divide_pct('ca.attributed_new_customers', 'dt.total_daily_new_patients') }} as new_patient_share_pct,

        -- Efficiency classification
        case
            when ca.roas >= 5 then 'excellent'
            when ca.roas >= 3 then 'good'
            when ca.roas >= 1 then 'break_even'
            when ca.roas > 0 then 'underperforming'
            else 'no_return'
        end as roas_tier,

        -- Day-of-week patterns
        dayofweek(ca.date) as day_of_week,
        dayname(ca.date) as day_name,

        -- Timestamps
        ca.created_at

    from channel_attribution ca
    left join channels ch on ca.channel_id = ch.channel_id
    left join daily_totals dt on ca.date = dt.date
)

select * from final

