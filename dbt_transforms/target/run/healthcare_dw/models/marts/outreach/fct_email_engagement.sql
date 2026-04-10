
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_email_engagement__dbt_tmp"
  
    as (
      

/*
    Email Engagement Fact

    Tracks email opens and clicks as unified engagement events.

    Grain: One row per engagement event (open or click)
*/

with opens as (
    select
        open_id as engagement_id,
        send_id,
        customer_id,
        'open' as engagement_type,
        null as url,
        opened_at as engaged_at
    from "food_delivery"."dev_staging"."stg_outreach__email_opens"
),

clicks as (
    select
        click_id as engagement_id,
        send_id,
        customer_id,
        'click' as engagement_type,
        link_url as url,
        clicked_at as engaged_at
    from "food_delivery"."dev_staging"."stg_outreach__email_clicks"
),

all_engagement as (
    select * from opens
    union all
    select * from clicks
),

sends as (
    select
        send_id,
        campaign_id,
        sent_at
    from "food_delivery"."dev_staging"."stg_outreach__email_sends"
),

campaigns as (
    select
        campaign_id,
        name as name
    from "food_delivery"."dev_staging"."stg_outreach__email_campaigns"
),

final as (
    select
        md5(cast(coalesce(cast(e.engagement_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(e.engagement_type as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as engagement_sk,

        e.engagement_id,
        e.send_id,
        e.customer_id,
        e.engagement_type,
        e.url,

        -- Campaign context
        s.campaign_id,
        c.name,

        -- Timing
        datediff('minute', s.sent_at, e.engaged_at) as minutes_since_send,

        -- Date dimensions
        date(e.engaged_at) as engagement_date,
        hour(e.engaged_at) as engagement_hour,
        dayofweek(e.engaged_at) as engagement_day_of_week,

        -- Metadata
        e.engaged_at,
        current_timestamp as dbt_updated_at

    from all_engagement e
    left join sends s on e.send_id::VARCHAR = s.send_id::VARCHAR
    left join campaigns c on s.campaign_id::VARCHAR = c.campaign_id::VARCHAR
)

select * from final
    );
  
  