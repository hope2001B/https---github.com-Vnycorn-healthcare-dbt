
  
  create view "food_delivery"."dev_intermediate"."int_outreach__channel_performance__dbt_tmp" as (
    

/*
    Channel Performance

    Aggregates marketing performance by channel (e.g., social, search, email,
    push, sms) combining ad performance with channel attribution data to give
    a unified view of each marketing channel's effectiveness.

    Grain: One row per marketing channel
*/

with channels as (
    select * from "food_delivery"."dev_staging"."stg_outreach__outreach_channels"
),

-- Ad-based channel metrics from impressions
ad_channel_impressions as (
    select
        i.channel,
        count(*) as total_impressions,
        sum(i.impression_cost) as total_impression_cost,
        count(distinct i.customer_id) as unique_users_reached
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
    group by i.channel
),

-- Ad-based channel clicks (via impression join)
ad_channel_clicks as (
    select
        i.channel,
        count(*) as total_clicks,
        sum(cl.click_cost) as total_click_cost,
        count(distinct cl.customer_id) as unique_clickers
    from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks" cl
    inner join "food_delivery"."dev_staging"."stg_outreach__campaign_impressions" i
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
        


    CASE
        WHEN sum(ca.cost) IS NULL OR sum(ca.cost) = 0
        THEN 0
        ELSE CAST(sum(ca.attributed_revenue) AS DOUBLE) / CAST(sum(ca.cost) AS DOUBLE)
    END

 as overall_roas
    from "food_delivery"."dev_staging"."stg_outreach__channel_attribution" ca
    group by ca.channel_id
),

final as (
    select
        -- Identifiers
        ch.channel_id,
        


    MD5(
        COALESCE(CAST(ch.channel_id AS VARCHAR), '_NULL_')
    )

 as channel_key,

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
        


    ROUND(
        CASE
            WHEN aci.total_impressions IS NULL OR aci.total_impressions = 0
            THEN 0
            ELSE (CAST(acl.total_clicks AS DOUBLE) / CAST(aci.total_impressions AS DOUBLE)) * 100
        END,
        2
    )

 as click_through_rate,
        


    CASE
        WHEN caa.attribution_cost IS NULL OR caa.attribution_cost = 0
        THEN 0
        ELSE CAST(caa.attributed_revenue AS DOUBLE) / CAST(caa.attribution_cost AS DOUBLE)
    END

 as roas,
        


    CASE
        WHEN acl.total_clicks IS NULL OR acl.total_clicks = 0
        THEN 0
        ELSE CAST(acl.total_click_cost AS DOUBLE) / CAST(acl.total_clicks AS DOUBLE)
    END

 as cost_per_click,
        


    CASE
        WHEN caa.attributed_orders IS NULL OR caa.attributed_orders = 0
        THEN 0
        ELSE CAST(caa.attribution_cost AS DOUBLE) / CAST(caa.attributed_orders AS DOUBLE)
    END

 as cost_per_encounter,
        


    CASE
        WHEN caa.attributed_new_customers IS NULL OR caa.attributed_new_customers = 0
        THEN 0
        ELSE CAST(caa.attribution_cost AS DOUBLE) / CAST(caa.attributed_new_customers AS DOUBLE)
    END

 as cost_per_new_patient,

        -- Efficiency score (composite)
        caa.overall_roas

    from channels ch
    left join ad_channel_impressions aci on ch.channel_id = aci.channel
    left join ad_channel_clicks acl on ch.channel_id = acl.channel
    left join channel_attribution_agg caa on ch.channel_id = caa.channel_id
)

select * from final
  );
