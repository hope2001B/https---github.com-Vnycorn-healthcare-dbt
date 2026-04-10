{{
    config(
        materialized='view',
        tags=['intermediate', 'marketing', 'spend', 'daily']
    )
}}

/*
    Daily Marketing Spend

    Aggregates all marketing spend (ad impressions, ad clicks, channel
    attribution costs) by day to provide a unified daily spend view for
    budget tracking, pacing, and trend analysis.

    Grain: One row per day
*/

with daily_impression_spend as (
    select
        date(timestamp) as spend_date,
        'impression' as cost_type,
        sum(impression_cost) as spend_amount,
        count(*) as event_count
    from {{ ref('stg_outreach__campaign_impressions') }}
    group by date(timestamp)
),

daily_click_spend as (
    select
        date(timestamp) as spend_date,
        'click' as cost_type,
        sum(click_cost) as spend_amount,
        count(*) as event_count
    from {{ ref('stg_outreach__campaign_clicks') }}
    group by date(timestamp)
),

daily_attribution_spend as (
    select
        date as spend_date,
        'attribution' as cost_type,
        sum(cost) as spend_amount,
        sum(attributed_orders) as event_count
    from {{ ref('stg_outreach__channel_attribution') }}
    group by date
),

-- All spend dates
all_dates as (
    select spend_date from daily_impression_spend
    union
    select spend_date from daily_click_spend
    union
    select spend_date from daily_attribution_spend
),

-- Daily revenue from conversions for ROAS
daily_conversion_revenue as (
    select
        date(timestamp) as spend_date,
        sum(conversion_value) as total_conversion_revenue,
        count(*) as total_conversions,
        count(distinct customer_id) as unique_converters
    from {{ ref('stg_outreach__campaign_conversions') }}
    group by date(timestamp)
),

-- Attribution-based revenue
daily_attribution_revenue as (
    select
        date as spend_date,
        sum(attributed_revenue) as total_attributed_revenue,
        sum(attributed_orders) as total_attributed_encounters,
        sum(attributed_new_customers) as total_new_patients
    from {{ ref('stg_outreach__channel_attribution') }}
    group by date
),

final as (
    select
        -- Identifiers
        {{ surrogate_key(['ad.spend_date']) }} as spend_daily_key,
        ad.spend_date,

        -- Spend by cost type
        coalesce(dis.spend_amount, 0) as impression_spend,
        coalesce(dcs.spend_amount, 0) as click_spend,
        coalesce(das.spend_amount, 0) as attribution_spend,

        -- Total ad spend (impressions + clicks)
        coalesce(dis.spend_amount, 0) + coalesce(dcs.spend_amount, 0) as total_ad_spend,

        -- Event counts
        coalesce(dis.event_count, 0) as total_impressions,
        coalesce(dcs.event_count, 0) as total_clicks,

        -- Revenue
        coalesce(dcr.total_conversion_revenue, 0) as total_conversion_revenue,
        coalesce(dcr.total_conversions, 0) as total_conversions,
        coalesce(dcr.unique_converters, 0) as unique_converters,
        coalesce(dar.total_attributed_revenue, 0) as total_attributed_revenue,
        coalesce(dar.total_attributed_encounters, 0) as total_attributed_encounters,
        coalesce(dar.total_new_patients, 0) as total_new_patients,

        -- Daily ROAS
        {{ safe_divide(
            'coalesce(dcr.total_conversion_revenue, 0)',
            'coalesce(dis.spend_amount, 0) + coalesce(dcs.spend_amount, 0)'
        ) }} as daily_ad_roas,

        {{ safe_divide(
            'dar.total_attributed_revenue',
            'das.spend_amount'
        ) }} as daily_attribution_roas,

        -- Cost efficiency
        {{ safe_divide(
            'coalesce(dis.spend_amount, 0) + coalesce(dcs.spend_amount, 0)',
            'dcs.event_count'
        ) }} as avg_cost_per_click,
        {{ safe_divide(
            'coalesce(dis.spend_amount, 0) + coalesce(dcs.spend_amount, 0)',
            'dcr.total_conversions'
        ) }} as avg_cost_per_conversion,

        -- Day-of-week
        dayofweek(ad.spend_date) as day_of_week,
        dayname(ad.spend_date) as day_name

    from all_dates ad
    left join daily_impression_spend dis on ad.spend_date = dis.spend_date
    left join daily_click_spend dcs on ad.spend_date = dcs.spend_date
    left join daily_attribution_spend das on ad.spend_date = das.spend_date
    left join daily_conversion_revenue dcr on ad.spend_date = dcr.spend_date
    left join daily_attribution_revenue dar on ad.spend_date = dar.spend_date
)

select * from final

