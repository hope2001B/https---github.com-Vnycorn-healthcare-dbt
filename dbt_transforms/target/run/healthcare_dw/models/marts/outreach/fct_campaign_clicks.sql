
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_campaign_clicks__dbt_tmp"
  
    as (
      

/*
    Ad Clicks Fact

    Records every ad click event with associated impression and cost data.

    Grain: One row per ad click
*/

with clicks as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks"
),

impressions as (
    select
        impression_id,
        creative_id,
        channel,
        platform,
        placement,
        impression_cost,
        timestamp as impression_at
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions"
),

creatives as (
    select
        creative_id,
        ad_group_id,
        name as creative_name
    from "food_delivery"."dev_staging"."stg_outreach__campaign_creatives"
),

ad_groups as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_groups"
),

final as (
    select
        md5(cast(coalesce(cast(c.event_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as click_sk,

        c.event_id,
        c.click_id,
        c.impression_id,
        c.customer_id,
        c.creative_id,
        c.landing_page,

        -- Cost
        coalesce(c.click_cost, 0) as click_cost,
        coalesce(i.impression_cost, 0) as impression_cost,

        -- Channel info from impression
        i.channel,
        i.platform,
        i.placement,

        -- Creative/campaign info
        ag.campaign_id,
        cr.ad_group_id,
        cr.creative_name,

        -- Time from impression to click
        datediff('second', i.impression_at, c.timestamp) as time_to_click_seconds,

        -- Date dimensions
        date(c.timestamp) as click_date,
        hour(c.timestamp) as click_hour,

        -- Metadata
        c.timestamp as clicked_at,
        current_timestamp as dbt_updated_at

    from clicks c
    left join impressions i on c.impression_id = i.impression_id
    left join creatives cr on c.creative_id::VARCHAR = cr.creative_id::VARCHAR
    left join ad_groups ag on cr.ad_group_id = ag.ad_group_id
)

select * from final
    );
  
  