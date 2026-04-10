{{
    config(
        materialized='view',
        tags=['intermediate', 'marketing', 'channels']
    )
}}

/*
    Channel Performance

    Aggregates marketing performance by channel (e.g., social, search, email,
    push, sms) combining ad performance with channel attribution data to give
    a unified view of each marketing channel's effectiveness.

    Grain: One row per marketing channel
*/

with channels as (
    select * from {{ ref('stg_outreach__outreach_channels') }}
),

-- Ad-based channel metrics from impressions
ad_channel_impressions as (
    select
        i.channel,
        count(*) as total_impressions,
        sum(i.impression_cost) as total_impression_cost,
        count(distinct i.customer_id) as unique_users_reached
    from {{ ref('stg_outreach__campaign_impressions') }} i
    group by i.channel
),

-- Ad-based channel clicks (via impression join)
ad_channel_clicks as (
    select
        i.channel,
        count(*) as total_clicks,
        sum(cl.click_cost) as total_click_cost,
        count(distinct cl.customer_id) as unique_clickers
    from {{ ref('stg_outreach__campaign_clicks') }} cl
    inner join {{ ref('stg_outreach__campaign_impressions') }} i
        on cl.impression_id = i.impression_id
    group by i.channel
),

-- Attribution-based channel metrics
channel_attribution_agg as (
    select
        ca.channel_id,
        sum(ca.attributed_orders) as attributed_orders,
        sum(ca.attributed_revenue) as attributed_revenue,
        sum(ca.attributed_new_customers) as attributed_new_customers,
        sum(ca.cost) as attribution_cost,
        {{ safe_divide('sum(ca.attributed_revenue)', 'sum(ca.cost)') }} as overall_roas
    from {{ ref('stg_outreach__channel_attribution') }} ca
    group by ca.channel_id
),

final as (
    select
        -- Identifiers
        ch.channel_id,
        {{ surrogate_key(['ch.channel_id']) }} as channel_key,

        -- Ad impression-based metrics (joined loosely by name)
        coalesce(aci.total_impressions, 0) as total_impressions,
        coalesce(aci.total_impression_cost, 0) as total_impression_cost,
        coalesce(aci.unique_users_reached, 0) as unique_users_reached,

        -- Ad click-based metrics
        coalesce(acl.total_clicks, 0) as total_clicks,
        coalesce(acl.total_click_cost, 0) as total_click_cost,
        coalesce(acl.unique_clickers, 0) as unique_clickers,

        -- Attribution-based metrics
        coalesce(caa.attributed_orders, 0) as attributed_orders,
        coalesce(caa.attributed_revenue, 0) as attributed_revenue,
        coalesce(caa.attributed_new_customers, 0) as attributed_new_customers,
        coalesce(caa.attribution_cost, 0) as attribution_cost,

        -- Total channel spend
        coalesce(aci.total_impression_cost, 0)
            + coalesce(acl.total_click_cost, 0) as total_ad_spend,

        -- Calculated rates
        {{ safe_divide_pct('acl.total_clicks', 'aci.total_impressions') }} as click_through_rate,
        {{ safe_divide('caa.attributed_revenue', 'caa.attribution_cost') }} as roas,
        {{ safe_divide('acl.total_click_cost', 'acl.total_clicks') }} as cost_per_click,
        {{ safe_divide('caa.attribution_cost', 'caa.attributed_orders') }} as cost_per_encounter,
        {{ safe_divide('caa.attribution_cost', 'caa.attributed_new_customers') }} as cost_per_new_patient,

        -- Efficiency score (composite)
        caa.overall_roas

    from channels ch
    left join ad_channel_impressions aci on ch.channel_id = aci.channel
    left join ad_channel_clicks acl on ch.channel_id = acl.channel
    left join channel_attribution_agg caa on ch.channel_id = caa.channel_id
)

select * from final

