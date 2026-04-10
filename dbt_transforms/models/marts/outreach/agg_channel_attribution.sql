{{
    config(
        materialized='table',
        unique_key='channel_attribution_sk',
        tags=['marts', 'marketing', 'aggregates', 'channel', 'attribution']
    )
}}

/*
    Channel Attribution Aggregate

    Lifetime attribution summary per channel with share-of-total calculations.

    Grain: One row per channel
*/

with daily as (
    select * from {{ ref('agg_channel_daily') }}
),

channel_totals as (
    select
        channel_id,
        sum(attributed_orders) as total_orders,
        sum(attributed_revenue) as total_revenue,
        sum(attributed_new_customers) as total_new_patients,
        sum(channel_cost) as total_cost,
        min(metric_date) as first_attribution_date,
        max(metric_date) as last_attribution_date,
        count(distinct metric_date) as active_days
    from daily
    group by channel_id
),

overall_totals as (
    select
        sum(attributed_orders) as grand_total_encounters,
        sum(attributed_revenue) as grand_total_revenue,
        sum(attributed_new_customers) as grand_total_new_patients,
        sum(channel_cost) as grand_total_cost
    from daily
),

channel_dim as (
    select * from {{ ref('dim_outreach_channel') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ct.channel_id']) }} as channel_attribution_sk,

        ct.channel_id,
        cd.channel_name,
        cd.channel_type,

        -- Absolute metrics
        coalesce(ct.total_orders, 0) as total_attributed_encounters,
        coalesce(ct.total_revenue, 0) as total_attributed_revenue,
        coalesce(ct.total_new_patients, 0) as total_new_patients,
        coalesce(ct.total_cost, 0) as total_cost,

        -- Share of totals
        {{ safe_divide_pct('ct.total_orders', 'ot.grand_total_encounters') }} as encounter_share_pct,
        {{ safe_divide_pct('ct.total_revenue', 'ot.grand_total_revenue') }} as revenue_share_pct,
        {{ safe_divide_pct('ct.total_new_patients', 'ot.grand_total_new_patients') }} as new_patient_share_pct,
        {{ safe_divide_pct('ct.total_cost', 'ot.grand_total_cost') }} as cost_share_pct,

        -- Efficiency
        {{ safe_divide('ct.total_revenue', 'ct.total_cost') }} as roas,
        {{ safe_divide('ct.total_cost', 'ct.total_orders') }} as cost_per_encounter,
        {{ safe_divide('ct.total_cost', 'ct.total_new_patients') }} as pac,
        {{ safe_divide('ct.total_revenue', 'ct.total_orders') }} as avg_encounter_value,

        -- Profitability
        coalesce(ct.total_revenue, 0) - coalesce(ct.total_cost, 0) as net_contribution,

        -- Time range
        ct.first_attribution_date,
        ct.last_attribution_date,
        ct.active_days,

        current_timestamp as dbt_updated_at

    from channel_totals ct
    cross join overall_totals ot
    left join channel_dim cd on ct.channel_id::VARCHAR = cd.channel_id::VARCHAR
)

select * from final


