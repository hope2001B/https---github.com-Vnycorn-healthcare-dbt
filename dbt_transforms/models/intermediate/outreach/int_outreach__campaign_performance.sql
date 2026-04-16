{{
    config(
        materialized='view',
        tags=['intermediate', 'marketing', 'campaigns']
    )
}}

/*
    Campaign Performance - Aggregate Marketing Metrics

    Rolls up impressions, clicks, conversions, and spend at the campaign level
    to provide a single-row-per-campaign performance summary. This is the primary
    intermediate model for campaign-level marketing analytics.

    Grain: One row per ad campaign
*/

with campaigns as (
    select * from {{ ref('stg_outreach__health_awareness_campaigns') }}
),

creatives as (
    select * from {{ ref('stg_outreach__campaign_creatives') }}
),

impressions as (
    select
        ag.campaign_id,
        count(*) as total_impressions,
        sum(i.impression_cost) as total_impression_cost,
        count(distinct i.patient_id) as unique_users_reached
    from {{ ref('stg_outreach__campaign_impressions') }} i
    inner join {{ ref('stg_outreach__campaign_creatives') }} cr
        on i.creative_id = cr.creative_id
    inner join {{ ref('stg_outreach__campaign_groups') }} ag
        on cr.ad_group_id = ag.ad_group_id
    group by ag.campaign_id
),

clicks as (
    select
        ag.campaign_id,
        count(*) as total_clicks,
        sum(cl.click_cost) as total_click_cost,
        count(distinct cl.patient_id) as unique_clickers
    from {{ ref('stg_outreach__campaign_clicks') }} cl
    inner join {{ ref('stg_outreach__campaign_impressions') }} i
        on cl.impression_id = i.impression_id
    inner join {{ ref('stg_outreach__campaign_creatives') }} cr
        on i.creative_id = cr.creative_id
    inner join {{ ref('stg_outreach__campaign_groups') }} ag
        on cr.ad_group_id = ag.ad_group_id
    group by ag.campaign_id
),

conversions as (
    select
        conv.attributed_to_campaign as campaign_id,
        count(*) as total_conversions,
        sum(conv.conversion_value) as total_conversion_value,
        count(distinct conv.patient_id) as unique_converters,
        count(distinct conv.appointment_id) as attributed_orders
    from {{ ref('stg_outreach__campaign_conversions') }} conv
    group by conv.attributed_to_campaign
),

final as (
    select
        -- Identifiers
        c.campaign_id,
        {{ surrogate_key(['c.campaign_id']) }} as campaign_key,

        -- Campaign attributes
        c.name as name,
        c.platform,
        c.objective,
        c.status as campaign_status,
        c.start_date,
        c.end_date,
        c.created_by,

        -- Budget and spend
        c.budget,
        c.spent as total_spent,
        {{ safe_divide('c.spent', 'c.budget') }} as budget_utilization_rate,

        -- Impression metrics
        coalesce(imp.total_impressions, 0) as total_impressions,
        coalesce(imp.total_impression_cost, 0) as total_impression_cost,
        coalesce(imp.unique_users_reached, 0) as unique_users_reached,

        -- Click metrics
        coalesce(clk.total_clicks, 0) as total_clicks,
        coalesce(clk.total_click_cost, 0) as total_click_cost,
        coalesce(clk.unique_clickers, 0) as unique_clickers,

        -- Conversion metrics
        coalesce(conv.total_conversions, 0) as total_conversions,
        coalesce(conv.total_conversion_value, 0) as total_conversion_value,
        coalesce(conv.unique_converters, 0) as unique_converters,
        coalesce(conv.attributed_orders, 0) as attributed_orders,

        -- Calculated rates
        {{ safe_divide_pct('clk.total_clicks', 'imp.total_impressions') }} as click_through_rate,
        {{ safe_divide_pct('conv.total_conversions', 'clk.total_clicks') }} as conversion_rate,
        {{ safe_divide('conv.total_conversion_value', 'c.spent') }} as roas,
        {{ safe_divide('c.spent', 'clk.total_clicks') }} as cost_per_click,
        {{ safe_divide('c.spent', 'conv.total_conversions') }} as cost_per_conversion,
        {{ safe_divide('c.spent', 'conv.attributed_orders') }} as cost_per_encounter,
        {{ safe_divide('imp.total_impression_cost', 'imp.total_impressions / 1000.0') }} as cpm,

        -- Net ROI
        coalesce(conv.total_conversion_value, 0) - coalesce(c.spent, 0) as net_profit,
        {{ safe_divide_pct(
            'conv.total_conversion_value - c.spent',
            'c.spent'
        ) }} as roi_pct,

        -- Campaign duration
        case
            when c.start_date is not null and c.end_date is not null
            then date_diff('day', c.start_date, c.end_date)
            else null
        end as campaign_duration_days,

        -- Timestamps
        c.created_at

    from campaigns c
    left join impressions imp on c.campaign_id = imp.campaign_id
    left join clicks clk on c.campaign_id = clk.campaign_id
    left join conversions conv on c.campaign_id = conv.campaign_id
)

select * from final

