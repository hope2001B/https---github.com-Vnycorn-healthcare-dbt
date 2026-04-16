{{
    config(
        materialized='view',
        tags=['intermediate', 'marketing', 'creatives']
    )
}}

/*
    Ad Creative Performance

    Measures individual creative asset performance across impressions, clicks,
    and conversions. Enables A/B testing of creative variants and identification
    of top-performing assets.

    Grain: One row per ad creative
*/

with creatives as (
    select * from {{ ref('stg_outreach__campaign_creatives') }}
),

campaigns as (
    select * from {{ ref('stg_outreach__health_awareness_campaigns') }}
),

ad_groups as (
    select * from {{ ref('stg_outreach__campaign_groups') }}
),

-- Impression metrics per creative
creative_impressions as (
    select
        creative_id,
        count(*) as total_impressions,
        sum(impression_cost) as total_impression_cost,
        count(distinct patient_id) as unique_users_reached,
        count(distinct channel) as channels_used,
        count(distinct platform) as platforms_used,
        min(timestamp) as first_impression_at,
        max(timestamp) as last_impression_at
    from {{ ref('stg_outreach__campaign_impressions') }}
    group by creative_id
),

-- Click metrics per creative
creative_clicks as (
    select
        i.creative_id,
        count(*) as total_clicks,
        sum(cl.click_cost) as total_click_cost,
        count(distinct cl.patient_id) as unique_clickers,
        count(distinct cl.landing_page) as distinct_landing_pages
    from {{ ref('stg_outreach__campaign_clicks') }} cl
    inner join {{ ref('stg_outreach__campaign_impressions') }} i
        on cl.impression_id = i.impression_id
    group by i.creative_id
),

-- Conversion metrics per creative (via click->impression->creative chain)
creative_conversions as (
    select
        i.creative_id,
        count(*) as total_conversions,
        sum(conv.conversion_value) as total_conversion_value,
        count(distinct conv.patient_id) as unique_converters,
        count(distinct conv.appointment_id) as attributed_orders
    from {{ ref('stg_outreach__campaign_conversions') }} conv
    inner join {{ ref('stg_outreach__campaign_clicks') }} cl
        on conv.click_id = cl.click_id
    inner join {{ ref('stg_outreach__campaign_impressions') }} i
        on cl.impression_id = i.impression_id
    group by i.creative_id
),

final as (
    select
        -- Identifiers
        cr.creative_id,
        {{ surrogate_key(['cr.creative_id']) }} as creative_key,
        ag.campaign_id,
        c.name as name,
        c.platform as campaign_platform,

        -- Creative attributes
        cr.name as creative_name,
        cr.creative_type,
        cr.creative_type as creative_format,
        cr.status as creative_status,

        -- Reach metrics
        coalesce(ci.total_impressions, 0) as total_impressions,
        coalesce(ci.total_impression_cost, 0) as total_impression_cost,
        coalesce(ci.unique_users_reached, 0) as unique_users_reached,
        coalesce(ci.channels_used, 0) as channels_used,
        coalesce(ci.platforms_used, 0) as platforms_used,
        ci.first_impression_at,
        ci.last_impression_at,

        -- Click metrics
        coalesce(cc.total_clicks, 0) as total_clicks,
        coalesce(cc.total_click_cost, 0) as total_click_cost,
        coalesce(cc.unique_clickers, 0) as unique_clickers,

        -- Conversion metrics
        coalesce(ccv.total_conversions, 0) as total_conversions,
        coalesce(ccv.total_conversion_value, 0) as total_conversion_value,
        coalesce(ccv.unique_converters, 0) as unique_converters,
        coalesce(ccv.attributed_orders, 0) as attributed_orders,

        -- Total spend
        coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0) as total_spend,

        -- Calculated rates
        {{ safe_divide_pct('cc.total_clicks', 'ci.total_impressions') }} as click_through_rate,
        {{ safe_divide_pct('ccv.total_conversions', 'cc.total_clicks') }} as conversion_rate,
        {{ safe_divide_pct('ccv.total_conversions', 'ci.total_impressions') }} as impression_to_conversion_rate,
        {{ safe_divide(
            'ccv.total_conversion_value',
            'coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0)'
        ) }} as roas,
        {{ safe_divide('cc.total_click_cost', 'cc.total_clicks') }} as cost_per_click,
        {{ safe_divide(
            'coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0)',
            'ccv.total_conversions'
        ) }} as cost_per_conversion,

        -- Performance classification
        case
            when {{ safe_divide_pct('cc.total_clicks', 'ci.total_impressions') }} >= 5 then 'top_performer'
            when {{ safe_divide_pct('cc.total_clicks', 'ci.total_impressions') }} >= 2 then 'above_average'
            when {{ safe_divide_pct('cc.total_clicks', 'ci.total_impressions') }} >= 0.5 then 'average'
            when ci.total_impressions > 0 then 'below_average'
            else 'no_data'
        end as ctr_performance_tier,

        -- Timestamps
        cr.created_at

    from creatives cr
    left join ad_groups ag on cr.ad_group_id = ag.ad_group_id
    left join campaigns c on ag.campaign_id = c.campaign_id
    left join creative_impressions ci on cr.creative_id = ci.creative_id
    left join creative_clicks cc on cr.creative_id = cc.creative_id
    left join creative_conversions ccv on cr.creative_id = ccv.creative_id
)

select * from final

