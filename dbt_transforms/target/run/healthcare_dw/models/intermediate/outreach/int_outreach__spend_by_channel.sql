
  
  create view "food_delivery"."dev_intermediate"."int_outreach__spend_by_channel__dbt_tmp" as (
    

/*
    Marketing Spend Breakdown by Channel

    Allocates marketing spend to channels and calculates per-channel efficiency
    metrics. Combines ad-level spend with attribution-based spend for a
    complete channel cost picture.

    Grain: One row per channel per date
*/

with channels as (
    select * from "food_delivery"."dev_staging"."stg_outreach__outreach_channels"
),

-- Ad impression spend by channel by day
channel_impression_spend as (
    select
        channel,
        date(timestamp) as spend_date,
        sum(impression_cost) as impression_spend,
        count(*) as impressions,
        count(distinct customer_id) as unique_users
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions"
    group by channel, date(timestamp)
),

-- Ad click spend by channel by day
channel_click_spend as (
    select
        i.channel,
        date(cl.timestamp) as spend_date,
        sum(cl.click_cost) as click_spend,
        count(*) as clicks,
        count(distinct cl.customer_id) as unique_clickers
    from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
        on cl.impression_id = i.impression_id
    group by i.channel, date(cl.timestamp)
),

-- Attribution-based spend by channel by day
channel_attribution_spend as (
    select
        channel_id,
        date,
        cost as attribution_cost,
        attributed_orders,
        attributed_revenue,
        attributed_new_customers,
        roas
    from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
),

-- Conversion revenue by channel by day
channel_conversion_revenue as (
    select
        i.channel,
        date(conv.timestamp) as spend_date,
        sum(conv.conversion_value) as conversion_revenue,
        count(*) as conversions,
        count(distinct conv.customer_id) as unique_converters
    from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions" conv
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
        on conv.click_id = cl.click_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
        on cl.impression_id = i.impression_id
    group by i.channel, date(conv.timestamp)
),

-- All channel-date combinations
all_channel_dates as (
    select channel, spend_date from channel_impression_spend
    union
    select channel, spend_date from channel_click_spend
    union
    select channel_id as channel, date as spend_date from channel_attribution_spend
),

-- Daily total spend for share calculation
daily_totals as (
    select
        spend_date,
        sum(total_channel_spend) as total_daily_spend
    from (
        select spend_date, sum(impression_spend) as total_channel_spend
        from channel_impression_spend group by spend_date
        union all
        select spend_date, sum(click_spend) from channel_click_spend group by spend_date
    ) t
    group by spend_date
),

final as (
    select
        -- Identifiers
        


    MD5(
        COALESCE(CAST(acd.channel AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(acd.spend_date AS VARCHAR), '_NULL_')
    )

 as channel_spend_key,
        acd.channel as channel_id,
        acd.spend_date,

        -- Impression spend
        coalesce(cis.impression_spend, 0) as impression_spend,
        coalesce(cis.impressions, 0) as impressions,
        coalesce(cis.unique_users, 0) as unique_users_reached,

        -- Click spend
        coalesce(ccs.click_spend, 0) as click_spend,
        coalesce(ccs.clicks, 0) as clicks,
        coalesce(ccs.unique_clickers, 0) as unique_clickers,

        -- Total ad spend
        coalesce(cis.impression_spend, 0) + coalesce(ccs.click_spend, 0) as total_ad_spend,

        -- Attribution metrics
        coalesce(cas.attribution_cost, 0) as attribution_cost,
        coalesce(cas.attributed_orders, 0) as attributed_orders,
        coalesce(cas.attributed_revenue, 0) as attributed_revenue,
        coalesce(cas.attributed_new_customers, 0) as attributed_new_customers,

        -- Conversion revenue
        coalesce(ccr.conversion_revenue, 0) as conversion_revenue,
        coalesce(ccr.conversions, 0) as conversions,
        coalesce(ccr.unique_converters, 0) as unique_converters,

        -- Rates
        


    ROUND(
        CASE
            WHEN cis.impressions IS NULL OR cis.impressions = 0
            THEN 0
            ELSE (CAST(ccs.clicks AS DOUBLE) / CAST(cis.impressions AS DOUBLE)) * 100
        END,
        2
    )

 as click_through_rate,
        


    ROUND(
        CASE
            WHEN ccs.clicks IS NULL OR ccs.clicks = 0
            THEN 0
            ELSE (CAST(ccr.conversions AS DOUBLE) / CAST(ccs.clicks AS DOUBLE)) * 100
        END,
        2
    )

 as conversion_rate,
        


    CASE
        WHEN coalesce(cis.impression_spend, 0) + coalesce(ccs.click_spend, 0) IS NULL OR coalesce(cis.impression_spend, 0) + coalesce(ccs.click_spend, 0) = 0
        THEN 0
        ELSE CAST(ccr.conversion_revenue AS DOUBLE) / CAST(coalesce(cis.impression_spend, 0) + coalesce(ccs.click_spend, 0) AS DOUBLE)
    END

 as ad_roas,
        


    CASE
        WHEN ccs.clicks IS NULL OR ccs.clicks = 0
        THEN 0
        ELSE CAST(ccs.click_spend AS DOUBLE) / CAST(ccs.clicks AS DOUBLE)
    END

 as cost_per_click,

        -- Share of daily total spend
        


    ROUND(
        CASE
            WHEN dt.total_daily_spend IS NULL OR dt.total_daily_spend = 0
            THEN 0
            ELSE (CAST(coalesce(cis.impression_spend, 0) + coalesce(ccs.click_spend, 0) AS DOUBLE) / CAST(dt.total_daily_spend AS DOUBLE)) * 100
        END,
        2
    )

 as share_of_daily_spend_pct,

        -- Day-of-week
        dayofweek(acd.spend_date) as day_of_week

    from all_channel_dates acd
    left join channel_impression_spend cis
        on acd.channel = cis.channel and acd.spend_date = cis.spend_date
    left join channel_click_spend ccs
        on acd.channel = ccs.channel and acd.spend_date = ccs.spend_date
    left join channel_attribution_spend cas
        on acd.channel = cas.channel_id and acd.spend_date = cas.date
    left join channel_conversion_revenue ccr
        on acd.channel = ccr.channel and acd.spend_date = ccr.spend_date
    left join daily_totals dt
        on acd.spend_date = dt.spend_date
)

select * from final
  );
