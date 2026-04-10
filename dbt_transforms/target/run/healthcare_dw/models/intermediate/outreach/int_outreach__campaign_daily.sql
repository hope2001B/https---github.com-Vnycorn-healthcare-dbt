
  
  create view "food_delivery"."dev_intermediate"."int_outreach__campaign_daily__dbt_tmp" as (
    

/*
    Daily Campaign Performance

    Breaks down campaign metrics by day to enable trend analysis,
    pacing evaluation, and daily budget monitoring.

    Grain: One row per campaign per day
*/

with campaigns as (
    select * from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

creatives as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_creatives"
),

daily_impressions as (
    select
        ag.campaign_id,
        date(i.timestamp) as activity_date,
        count(*) as impressions,
        sum(i.impression_cost) as impression_cost,
        count(distinct i.customer_id) as unique_users_reached
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_creatives" cr
        on i.creative_id = cr.creative_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_groups" ag
        on cr.ad_group_id = ag.ad_group_id
    group by ag.campaign_id, date(i.timestamp)
),

daily_clicks as (
    select
        ag.campaign_id,
        date(cl.timestamp) as activity_date,
        count(*) as clicks,
        sum(cl.click_cost) as click_cost,
        count(distinct cl.customer_id) as unique_clickers
    from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
        on cl.impression_id = i.impression_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_creatives" cr
        on i.creative_id = cr.creative_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_groups" ag
        on cr.ad_group_id = ag.ad_group_id
    group by ag.campaign_id, date(cl.timestamp)
),

daily_conversions as (
    select
        attributed_to_campaign as campaign_id,
        date(timestamp) as activity_date,
        count(*) as conversions,
        sum(conversion_value) as conversion_value,
        count(distinct customer_id) as unique_converters,
        count(distinct order_id) as attributed_orders
    from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions"
    group by attributed_to_campaign, date(timestamp)
),

-- Combine all daily activity dates per campaign
all_campaign_dates as (
    select campaign_id, activity_date from daily_impressions
    union
    select campaign_id, activity_date from daily_clicks
    union
    select campaign_id, activity_date from daily_conversions
),

final as (
    select
        -- Identifiers
        


    MD5(
        COALESCE(CAST(c.campaign_id AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(acd.activity_date AS VARCHAR), '_NULL_')
    )

 as campaign_daily_key,
        c.campaign_id,
        acd.activity_date,

        -- Campaign attributes
        c.name as name,
        c.platform,
        c.objective,
        c.status as campaign_status,
        c.budget as campaign_budget,

        -- Daily impression metrics
        coalesce(di.impressions, 0) as impressions,
        coalesce(di.impression_cost, 0) as impression_cost,
        coalesce(di.unique_users_reached, 0) as unique_users_reached,

        -- Daily click metrics
        coalesce(dc.clicks, 0) as clicks,
        coalesce(dc.click_cost, 0) as click_cost,
        coalesce(dc.unique_clickers, 0) as unique_clickers,

        -- Daily conversion metrics
        coalesce(dconv.conversions, 0) as conversions,
        coalesce(dconv.conversion_value, 0) as conversion_value,
        coalesce(dconv.unique_converters, 0) as unique_converters,
        coalesce(dconv.attributed_orders, 0) as attributed_orders,

        -- Daily total spend
        coalesce(di.impression_cost, 0) + coalesce(dc.click_cost, 0) as daily_spend,

        -- Daily calculated rates
        


    ROUND(
        CASE
            WHEN di.impressions IS NULL OR di.impressions = 0
            THEN 0
            ELSE (CAST(dc.clicks AS DOUBLE) / CAST(di.impressions AS DOUBLE)) * 100
        END,
        2
    )

 as click_through_rate,
        


    ROUND(
        CASE
            WHEN dc.clicks IS NULL OR dc.clicks = 0
            THEN 0
            ELSE (CAST(dconv.conversions AS DOUBLE) / CAST(dc.clicks AS DOUBLE)) * 100
        END,
        2
    )

 as conversion_rate,
        


    CASE
        WHEN coalesce(di.impression_cost, 0) + coalesce(dc.click_cost, 0) IS NULL OR coalesce(di.impression_cost, 0) + coalesce(dc.click_cost, 0) = 0
        THEN 0
        ELSE CAST(dconv.conversion_value AS DOUBLE) / CAST(coalesce(di.impression_cost, 0) + coalesce(dc.click_cost, 0) AS DOUBLE)
    END

 as daily_roas,
        


    CASE
        WHEN dc.clicks IS NULL OR dc.clicks = 0
        THEN 0
        ELSE CAST(dc.click_cost AS DOUBLE) / CAST(dc.clicks AS DOUBLE)
    END

 as cost_per_click,
        


    CASE
        WHEN dconv.conversions IS NULL OR dconv.conversions = 0
        THEN 0
        ELSE CAST(coalesce(di.impression_cost, 0) + coalesce(dc.click_cost, 0) AS DOUBLE) / CAST(dconv.conversions AS DOUBLE)
    END

 as cost_per_conversion,

        -- Day-of-week for pattern analysis
        dayofweek(acd.activity_date) as day_of_week,
        dayname(acd.activity_date) as day_name

    from all_campaign_dates acd
    inner join campaigns c on acd.campaign_id = c.campaign_id
    left join daily_impressions di
        on acd.campaign_id = di.campaign_id and acd.activity_date = di.activity_date
    left join daily_clicks dc
        on acd.campaign_id = dc.campaign_id and acd.activity_date = dc.activity_date
    left join daily_conversions dconv
        on acd.campaign_id = dconv.campaign_id and acd.activity_date = dconv.activity_date
)

select * from final
  );
