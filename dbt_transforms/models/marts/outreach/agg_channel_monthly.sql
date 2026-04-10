{{
    config(
        materialized='table',
        unique_key='channel_monthly_sk',
        tags=['marts', 'marketing', 'aggregates', 'channel', 'monthly']
    )
}}

/*
    Channel Monthly Aggregate

    Monthly rollup of marketing channel performance.

    Grain: One row per channel per month
*/

with daily as (
    select * from {{ ref('agg_channel_daily') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['channel_id', "date_trunc('month', metric_date)"]) }} as channel_monthly_sk,

        channel_id,
        date_trunc('month', metric_date)::date as month_start_date,
        extract(year from metric_date) as metric_year,
        extract(month from metric_date) as metric_month,

        -- Attribution metrics
        sum(attributed_orders) as attributed_orders,
        sum(attributed_revenue) as attributed_revenue,
        sum(attributed_new_customers) as attributed_new_customers,

        -- Cost
        sum(channel_cost) as total_cost,

        -- Efficiency
        {{ safe_divide('sum(attributed_revenue)', 'sum(channel_cost)') }} as roas,
        {{ safe_divide('sum(channel_cost)', 'sum(attributed_orders)') }} as cost_per_encounter,
        {{ safe_divide('sum(channel_cost)', 'sum(attributed_new_customers)') }} as cost_per_new_patient,
        {{ safe_divide('sum(attributed_revenue)', 'sum(attributed_orders)') }} as avg_revenue_per_encounter,

        -- Profitability
        sum(attributed_revenue) - sum(channel_cost) as net_contribution,
        {{ safe_divide_pct('sum(attributed_revenue) - sum(channel_cost)', 'sum(attributed_revenue)') }} as margin_pct,

        -- Activity
        count(distinct metric_date) as active_days,

        current_timestamp as dbt_updated_at

    from daily
    group by
        channel_id,
        date_trunc('month', metric_date),
        extract(year from metric_date),
        extract(month from metric_date)
)

select * from final


