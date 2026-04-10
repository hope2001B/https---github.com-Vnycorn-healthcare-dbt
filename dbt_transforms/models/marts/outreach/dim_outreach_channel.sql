{{
    config(
        materialized='table',
        unique_key='channel_sk',
        tags=['marts', 'marketing', 'dimensions', 'channel']
    )
}}

/*
    Marketing Channel Dimension

    Dimension table for all marketing channels with attribution and cost metadata.

    Grain: One row per marketing channel
*/

with channels as (
    select * from {{ ref('stg_outreach__outreach_channels') }}
),

channel_attribution as (
    select
        channel_id,
        sum(attributed_orders) as total_attributed_encounters,
        sum(attributed_revenue) as total_attributed_revenue,
        sum(attributed_new_customers) as total_attributed_new_patients,
        sum(cost) as total_cost,
        avg(roas) as avg_roas
    from {{ ref('stg_outreach__channel_attribution') }}
    group by channel_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.channel_id']) }} as channel_sk,

        c.channel_id,
        c.name as channel_name,
        c.cost_model as channel_type,
        c.is_active,
        null as description,

        -- Attribution metrics
        coalesce(ca.total_attributed_encounters, 0) as total_attributed_encounters,
        coalesce(ca.total_attributed_revenue, 0) as total_attributed_revenue,
        coalesce(ca.total_attributed_new_patients, 0) as total_attributed_new_patients,
        coalesce(ca.total_cost, 0) as total_cost,
        coalesce(ca.avg_roas, 0) as avg_roas,

        -- Efficiency
        {{ safe_divide('ca.total_attributed_revenue', 'ca.total_cost') }} as revenue_per_dollar_spent,
        {{ safe_divide('ca.total_cost', 'ca.total_attributed_new_patients') }} as cost_per_new_patient,

        c.created_at,
        current_timestamp as dbt_updated_at

    from channels c
    left join channel_attribution ca on c.channel_id::VARCHAR = ca.channel_id::VARCHAR
)

select * from final


