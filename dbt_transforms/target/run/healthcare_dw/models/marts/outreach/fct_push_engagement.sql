
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_push_engagement__dbt_tmp"
  
    as (
      

/*
    Push Notification Engagement Fact

    Tracks push notification sends and opens.

    Grain: One row per push send with open status
*/

with sends as (
    select * from "food_delivery"."dev_staging"."stg_outreach__push_sends"
),

opens as (
    select
        send_id,
        count(*) as open_count,
        min(opened_at) as first_opened_at
    from "food_delivery"."dev_staging"."stg_outreach__push_opens"
    group by send_id
),

notifications as (
    select
        notification_id,
        title,
        body as message,
        notification_type as status,
        status as notification_status,
        scheduled_at
    from "food_delivery"."dev_staging"."stg_outreach__push_notifications"
),

final as (
    select
        md5(cast(coalesce(cast(s.send_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as push_engagement_sk,

        s.send_id,
        s.notification_id,
        s.customer_id,

        -- Notification context
        n.title as notification_title,
        n.status,
        n.notification_status,

        -- encounter status
        s.status as send_status,
        case when s.status = 'completed' then true else false end as is_completed,

        -- Engagement
        case when o.open_count > 0 then true else false end as is_opened,
        coalesce(o.open_count, 0) as open_count,

        -- Timing
        o.first_opened_at,
        datediff('minute', s.sent_at, o.first_opened_at) as minutes_to_open,

        -- Date dimensions
        date(s.sent_at) as send_date,
        hour(s.sent_at) as send_hour,

        -- Metadata
        s.sent_at,
        current_timestamp as dbt_updated_at

    from sends s
    left join opens o on s.send_id = o.send_id
    left join notifications n on s.notification_id::VARCHAR = n.notification_id::VARCHAR
)

select * from final
    );
  
  