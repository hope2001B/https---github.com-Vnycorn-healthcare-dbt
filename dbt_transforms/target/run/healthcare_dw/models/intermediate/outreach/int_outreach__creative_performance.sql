
  
  create view "food_delivery"."dev_intermediate"."int_outreach__creative_performance__dbt_tmp" as (
    

/*
    Ad Creative Performance

    Measures individual creative asset performance across impressions, clicks,
    and conversions. Enables A/B testing of creative variants and identification
    of top-performing assets.

    Grain: One row per ad creative
*/

with creatives as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_creatives"
),

campaigns as (
    select * from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

ad_groups as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_groups"
),

-- Impression metrics per creative
creative_impressions as (
    select
        creative_id,
        count(*) as total_impressions,
        sum(impression_cost) as total_impression_cost,
        count(distinct customer_id) as unique_users_reached,
        count(distinct channel) as channels_used,
        count(distinct platform) as platforms_used,
        min(timestamp) as first_impression_at,
        max(timestamp) as last_impression_at
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions"
    group by creative_id
),

-- Click metrics per creative
creative_clicks as (
    select
        i.creative_id,
        count(*) as total_clicks,
        sum(cl.click_cost) as total_click_cost,
        count(distinct cl.customer_id) as unique_clickers,
        count(distinct cl.landing_page) as distinct_landing_pages
    from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
        on cl.impression_id = i.impression_id
    group by i.creative_id
),

-- Conversion metrics per creative (via click->impression->creative chain)
creative_conversions as (
    select
        i.creative_id,
        count(*) as total_conversions,
        sum(conv.conversion_value) as total_conversion_value,
        count(distinct conv.customer_id) as unique_converters,
        count(distinct conv.order_id) as attributed_orders
    from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions" conv
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
        on conv.click_id = cl.click_id
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
        on cl.impression_id = i.impression_id
    group by i.creative_id
),

final as (
    select
        -- Identifiers
        cr.creative_id,
        


    MD5(
        COALESCE(CAST(cr.creative_id AS VARCHAR), '_NULL_')
    )

 as creative_key,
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
        


    ROUND(
        CASE
            WHEN ci.total_impressions IS NULL OR ci.total_impressions = 0
            THEN 0
            ELSE (CAST(cc.total_clicks AS DOUBLE) / CAST(ci.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 as click_through_rate,
        


    ROUND(
        CASE
            WHEN cc.total_clicks IS NULL OR cc.total_clicks = 0
            THEN 0
            ELSE (CAST(ccv.total_conversions AS DOUBLE) / CAST(cc.total_clicks AS DOUBLE)) * 100
        END,
        2
    )

 as conversion_rate,
        


    ROUND(
        CASE
            WHEN ci.total_impressions IS NULL OR ci.total_impressions = 0
            THEN 0
            ELSE (CAST(ccv.total_conversions AS DOUBLE) / CAST(ci.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 as impression_to_conversion_rate,
        


    CASE
        WHEN coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0) IS NULL OR coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0) = 0
        THEN 0
        ELSE CAST(ccv.total_conversion_value AS DOUBLE) / CAST(coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0) AS DOUBLE)
    END

 as roas,
        


    CASE
        WHEN cc.total_clicks IS NULL OR cc.total_clicks = 0
        THEN 0
        ELSE CAST(cc.total_click_cost AS DOUBLE) / CAST(cc.total_clicks AS DOUBLE)
    END

 as cost_per_click,
        


    CASE
        WHEN ccv.total_conversions IS NULL OR ccv.total_conversions = 0
        THEN 0
        ELSE CAST(coalesce(ci.total_impression_cost, 0) + coalesce(cc.total_click_cost, 0) AS DOUBLE) / CAST(ccv.total_conversions AS DOUBLE)
    END

 as cost_per_conversion,

        -- Performance classification
        case
            when 


    ROUND(
        CASE
            WHEN ci.total_impressions IS NULL OR ci.total_impressions = 0
            THEN 0
            ELSE (CAST(cc.total_clicks AS DOUBLE) / CAST(ci.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 >= 5 then 'top_performer'
            when 


    ROUND(
        CASE
            WHEN ci.total_impressions IS NULL OR ci.total_impressions = 0
            THEN 0
            ELSE (CAST(cc.total_clicks AS DOUBLE) / CAST(ci.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 >= 2 then 'above_average'
            when 


    ROUND(
        CASE
            WHEN ci.total_impressions IS NULL OR ci.total_impressions = 0
            THEN 0
            ELSE (CAST(cc.total_clicks AS DOUBLE) / CAST(ci.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 >= 0.5 then 'average'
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
  );
