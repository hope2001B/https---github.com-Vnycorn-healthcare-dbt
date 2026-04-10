{{
    config(
        materialized='table',
        unique_key='acquisition_channel_sk',
        tags=['marts', 'marketing', 'aggregates', 'acquisition', 'channel']
    )
}}

/*
    patient Acquisition by Channel Aggregate

    patient acquisition metrics broken down by marketing channel.

    Grain: One row per channel
*/

with channel_attribution as (
    select * from {{ ref('stg_outreach__channel_attribution') }}
),

channel_dim as (
    select * from {{ ref('dim_outreach_channel') }}
),

channel_metrics as (
    select
        channel_id,
        sum(attributed_new_customers) as total_new_patients,
        sum(attributed_orders) as total_attributed_encounters,
        sum(attributed_revenue) as total_attributed_revenue,
        sum(cost) as total_cost,
        avg(roas) as avg_roas,
        min(date) as first_attribution_date,
        max(date) as last_attribution_date
    from channel_attribution
    group by channel_id
),

overall_totals as (
    select
        sum(attributed_new_customers) as grand_total_new_patients,
        sum(cost) as grand_total_cost
    from channel_attribution
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cm.channel_id']) }} as acquisition_channel_sk,

        cm.channel_id,
        cd.channel_name,
        cd.channel_type,

        -- Volume
        coalesce(cm.total_new_patients, 0) as total_new_patients,
        coalesce(cm.total_attributed_encounters, 0) as total_attributed_encounters,
        coalesce(cm.total_attributed_revenue, 0) as total_attributed_revenue,

        -- Cost
        coalesce(cm.total_cost, 0) as total_cost,
        {{ safe_divide('cm.total_cost', 'cm.total_new_patients') }} as pac,

        -- Efficiency
        coalesce(cm.avg_roas, 0) as avg_roas,
        {{ safe_divide('cm.total_attributed_revenue', 'cm.total_new_patients') }} as revenue_per_new_patient,
        {{ safe_divide('cm.total_attributed_encounters', 'cm.total_new_patients') }} as encounters_per_new_patient,

        -- Share
        {{ safe_divide_pct('cm.total_new_patients', 'ot.grand_total_new_patients') }} as patient_share_pct,
        {{ safe_divide_pct('cm.total_cost', 'ot.grand_total_cost') }} as cost_share_pct,

        -- Date range
        cm.first_attribution_date,
        cm.last_attribution_date,

        current_timestamp as dbt_updated_at

    from channel_metrics cm
    cross join overall_totals ot
    left join channel_dim cd on cm.channel_id::VARCHAR = cd.channel_id::VARCHAR
)

select * from final


