
  
  create view "food_delivery"."dev_intermediate"."int_outreach__campaign_performance__dbt_tmp" as (
    

/*
    Campaign Performance - Aggregate Marketing Metrics

    Rolls up impressions, clicks, conversions, and spend at the campaign level
    to provide a single-row-per-campaign performance summary. This is the primary
    intermediate model for campaign-level marketing analytics.

    Grain: One row per ad campaign
*/

with campaigns as (
    select * from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

creatives as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_creatives"
),

impressions as (
    select
        ag.campaign_id,
        count(*) as total_impressions,
        sum(i.impression_cost) as total_impression_cost,
        count(distinct i.customer_id) as unique_users_reached
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_creatives" cr
        on i.creative_id = cr.creative_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_groups" ag
        on cr.ad_group_id = ag.ad_group_id
    group by ag.campaign_id
),

clicks as (
    select
        ag.campaign_id,
        count(*) as total_clicks,
        sum(cl.click_cost) as total_click_cost,
        count(distinct cl.customer_id) as unique_clickers
    from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
        on cl.impression_id = i.impression_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_creatives" cr
        on i.creative_id = cr.creative_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_groups" ag
        on cr.ad_group_id = ag.ad_group_id
    group by ag.campaign_id
),

conversions as (
    select
        conv.attributed_to_campaign as campaign_id,
        count(*) as total_conversions,
        sum(conv.conversion_value) as total_conversion_value,
        count(distinct conv.customer_id) as unique_converters,
        count(distinct conv.order_id) as attributed_orders
    from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions" conv
    group by conv.attributed_to_campaign
),

final as (
    select
        -- Identifiers
        c.campaign_id,
        


    MD5(
        COALESCE(CAST(c.campaign_id AS VARCHAR), '_NULL_')
    )

 as campaign_key,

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
        


    CASE
        WHEN c.budget IS NULL OR c.budget = 0
        THEN 0
        ELSE CAST(c.spent AS DOUBLE) / CAST(c.budget AS DOUBLE)
    END

 as budget_utilization_rate,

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
        


    ROUND(
        CASE
            WHEN imp.total_impressions IS NULL OR imp.total_impressions = 0
            THEN 0
            ELSE (CAST(clk.total_clicks AS DOUBLE) / CAST(imp.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 as click_through_rate,
        


    ROUND(
        CASE
            WHEN clk.total_clicks IS NULL OR clk.total_clicks = 0
            THEN 0
            ELSE (CAST(conv.total_conversions AS DOUBLE) / CAST(clk.total_clicks AS DOUBLE)) * 100
        END,
        2
    )

 as conversion_rate,
        


    CASE
        WHEN c.spent IS NULL OR c.spent = 0
        THEN 0
        ELSE CAST(conv.total_conversion_value AS DOUBLE) / CAST(c.spent AS DOUBLE)
    END

 as roas,
        


    CASE
        WHEN clk.total_clicks IS NULL OR clk.total_clicks = 0
        THEN 0
        ELSE CAST(c.spent AS DOUBLE) / CAST(clk.total_clicks AS DOUBLE)
    END

 as cost_per_click,
        


    CASE
        WHEN conv.total_conversions IS NULL OR conv.total_conversions = 0
        THEN 0
        ELSE CAST(c.spent AS DOUBLE) / CAST(conv.total_conversions AS DOUBLE)
    END

 as cost_per_conversion,
        


    CASE
        WHEN conv.attributed_orders IS NULL OR conv.attributed_orders = 0
        THEN 0
        ELSE CAST(c.spent AS DOUBLE) / CAST(conv.attributed_orders AS DOUBLE)
    END

 as cost_per_encounter,
        


    CASE
        WHEN imp.total_impressions / 1000.0 IS NULL OR imp.total_impressions / 1000.0 = 0
        THEN 0
        ELSE CAST(imp.total_impression_cost AS DOUBLE) / CAST(imp.total_impressions / 1000.0 AS DOUBLE)
    END

 as cpm,

        -- Net ROI
        coalesce(conv.total_conversion_value, 0) - coalesce(c.spent, 0) as net_profit,
        


    ROUND(
        CASE
            WHEN c.spent IS NULL OR c.spent = 0
            THEN 0
            ELSE (CAST(conv.total_conversion_value - c.spent AS DOUBLE) / CAST(c.spent AS DOUBLE)) * 100
        END,
        2
    )

 as roi_pct,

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
  );
