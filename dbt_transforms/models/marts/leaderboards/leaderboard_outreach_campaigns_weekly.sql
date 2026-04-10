{{
    config(
        materialized='table',
        tags=['marts', 'leaderboards', 'marketing', 'campaigns', 'weekly']
    )
}}

/*
    Leaderboard: Top Campaigns Weekly

    Ranks marketing campaigns by conversions, ROAS, and spend efficiency
    per week.

    Grain: One row per campaign per week
*/

with campaigns as (
    select * from {{ ref('stg_outreach__health_awareness_campaigns') }}
),

conversions as (
    select * from {{ ref('stg_outreach__campaign_conversions') }}
),

weekly_campaign_performance as (
    select
        c.attributed_to_campaign as campaign_id,
        date_trunc('week', c.timestamp) as week_start,
        count(*) as total_conversions,
        count(distinct c.customer_id) as converted_patients,
        sum(c.conversion_value) as total_conversion_value
    from conversions c
    group by c.attributed_to_campaign, date_trunc('week', c.timestamp)
),

final as (
    select
        wcp.campaign_id,
        camp.name as name,
        camp.platform as campaign_platform,
        wcp.week_start,
        wcp.total_conversions,
        wcp.converted_patients,
        round(wcp.total_conversion_value, 2) as total_conversion_value,
        round(camp.spent, 2) as total_campaign_spend,
        round(camp.budget, 2) as campaign_budget,

        -- Efficiency
        round({{ safe_divide('wcp.total_conversion_value', 'camp.spent') }}, 2) as roas,
        round({{ safe_divide('camp.spent', 'wcp.converted_patients') }}, 2) as cost_per_acquisition,
        round({{ safe_divide('wcp.total_conversion_value', 'wcp.total_conversions') }}, 2) as avg_conversion_value,

        row_number() over (partition by wcp.week_start order by wcp.total_conversion_value desc) as rank_by_value,
        row_number() over (partition by wcp.week_start order by wcp.total_conversions desc) as rank_by_conversions,

        current_timestamp as dbt_updated_at

    from weekly_campaign_performance wcp
    inner join campaigns camp on wcp.campaign_id = camp.campaign_id
)

select * from final

