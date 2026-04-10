{{
    config(
        materialized='table',
        unique_key='channel_daily_sk',
        tags=['marts', 'marketing', 'aggregates', 'channel', 'daily']
    )
}}

/*
    Channel Daily Aggregate

    Daily performance metrics per marketing channel.

    Grain: One row per channel per day
*/

with attribution as (
    select * from {{ ref('stg_outreach__channel_attribution') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['channel_id', 'date']) }} as channel_daily_sk,

        channel_id,
        date as metric_date,

        -- Attribution metrics
        coalesce(attributed_orders, 0) as attributed_orders,
        coalesce(attributed_revenue, 0) as attributed_revenue,
        coalesce(attributed_new_customers, 0) as attributed_new_customers,

        -- Cost
        coalesce(cost, 0) as channel_cost,

        -- Efficiency
        coalesce(roas, 0) as roas,
        {{ safe_divide('attributed_revenue', 'cost') }} as revenue_per_dollar_spent,
        {{ safe_divide('cost', 'attributed_orders') }} as cost_per_encounter,
        {{ safe_divide('cost', 'attributed_new_customers') }} as cost_per_new_patient,
        {{ safe_divide('attributed_revenue', 'attributed_orders') }} as revenue_per_encounter,

        -- Profitability
        coalesce(attributed_revenue, 0) - coalesce(cost, 0) as net_contribution,

        created_at,
        current_timestamp as dbt_updated_at

    from attribution
)

select * from final


