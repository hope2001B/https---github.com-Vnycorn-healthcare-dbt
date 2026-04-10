{{
    config(
        materialized='table',
        unique_key='impression_sk',
        tags=['marts', 'marketing', 'facts', 'impressions']
    )
}}

/*
    Ad Impressions Fact

    Records every ad impression served across channels and platforms.

    Grain: One row per ad impression
*/

with impressions as (
    select * from {{ ref('stg_outreach__campaign_impressions') }}
),

creatives as (
    select * from {{ ref('stg_outreach__campaign_creatives') }}
),

ad_groups as (
    select * from {{ ref('stg_outreach__campaign_groups') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['i.impression_id']) }} as impression_sk,

        i.impression_id,
        i.creative_id,
        i.customer_id,

        -- Channel and placement
        i.channel,
        i.platform,
        i.placement,

        -- Cost
        coalesce(i.impression_cost, 0) as impression_cost,

        -- Creative details
        cr.name as creative_name,
        ag.campaign_id,
        cr.ad_group_id,
        cr.creative_type,

        -- Date dimensions
        date(i.timestamp) as impression_date,
        hour(i.timestamp) as impression_hour,
        dayofweek(i.timestamp) as impression_day_of_week,

        -- Metadata
        i.timestamp as impression_at,
        current_timestamp as dbt_updated_at

    from impressions i
    left join creatives cr on i.creative_id::VARCHAR = cr.creative_id::VARCHAR
    left join ad_groups ag on cr.ad_group_id = ag.ad_group_id
)

select * from final


