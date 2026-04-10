
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_email_sends__dbt_tmp"
  
    as (
      

/*
    Email Sends Fact

    Records every email sent as part of email marketing campaigns.

    Grain: One row per email send
*/

with sends as (
    select * from "food_delivery"."dev_staging"."stg_outreach__email_sends"
),

campaigns as (
    select
        campaign_id,
        name as name,
        status as campaign_status
    from "food_delivery"."dev_staging"."stg_outreach__email_campaigns"
),

opens as (
    select
        send_id,
        count(*) as open_count,
        min(opened_at) as first_opened_at
    from "food_delivery"."dev_staging"."stg_outreach__email_opens"
    group by send_id
),

clicks as (
    select
        send_id,
        count(*) as click_count,
        min(clicked_at) as first_clicked_at
    from "food_delivery"."dev_staging"."stg_outreach__email_clicks"
    group by send_id
),

final as (
    select
        md5(cast(coalesce(cast(s.send_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as email_send_sk,

        s.send_id,
        s.campaign_id,
        s.customer_id,

        -- Campaign context
        c.name,
        c.campaign_status,

        -- encounter status
        s.status as send_status,
        case when s.status = 'completed' then true else false end as is_completed,
        case when s.status = 'bounced' then true else false end as is_bounced,

        -- Engagement flags
        case when o.open_count > 0 then true else false end as is_opened,
        case when cl.click_count > 0 then true else false end as is_clicked,

        -- Engagement metrics
        coalesce(o.open_count, 0) as open_count,
        coalesce(cl.click_count, 0) as click_count,

        -- Timing
        o.first_opened_at,
        cl.first_clicked_at,
        datediff('minute', s.sent_at, o.first_opened_at) as minutes_to_open,
        datediff('minute', s.sent_at, cl.first_clicked_at) as minutes_to_click,

        -- Date dimensions
        date(s.sent_at) as send_date,
        hour(s.sent_at) as send_hour,

        -- Metadata
        s.sent_at,
        current_timestamp as dbt_updated_at

    from sends s
    left join campaigns c on s.campaign_id::VARCHAR = c.campaign_id::VARCHAR
    left join opens o on s.send_id::VARCHAR = o.send_id::VARCHAR
    left join clicks cl on s.send_id::VARCHAR = cl.send_id::VARCHAR
)

select * from final
    );
  
  