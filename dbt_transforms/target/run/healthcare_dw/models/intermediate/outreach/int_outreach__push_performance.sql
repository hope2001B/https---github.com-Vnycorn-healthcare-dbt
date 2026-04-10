
  
  create view "food_delivery"."dev_intermediate"."int_outreach__push_performance__dbt_tmp" as (
    

/*
    Push Notification Performance

    Aggregates push notification metrics (sends, opens) at the notification
    campaign level to evaluate mobile engagement effectiveness.

    Grain: One row per push notification campaign
*/

with push_notifications as (
    select * from "food_delivery"."dev_staging"."stg_outreach__push_notifications"
),

sends_agg as (
    select
        notification_id,
        count(*) as total_sends,
        count(distinct customer_id) as unique_recipients,
        min(sent_at) as first_send_at,
        max(sent_at) as last_send_at
    from "food_delivery"."dev_staging"."stg_outreach__push_sends"
    group by notification_id
),

opens_agg as (
    select
        ps.notification_id,
        count(*) as total_opens,
        count(distinct po.customer_id) as unique_openers,
        min(po.opened_at) as first_open_at,
        max(po.opened_at) as last_open_at,
        -- Average time from send to open
        avg(date_diff('second', ps.sent_at, po.opened_at)) as avg_time_to_open_seconds
    from "food_delivery"."dev_staging"."stg_outreach__push_opens" po
    inner join "food_delivery"."dev_staging"."stg_outreach__push_sends" ps
        on po.send_id = ps.send_id
    group by ps.notification_id
),

final as (
    select
        -- Identifiers
        pn.notification_id,
        


    MD5(
        COALESCE(CAST(pn.notification_id AS VARCHAR), '_NULL_')
    )

 as push_notification_key,

        -- Notification attributes
        pn.title as notification_title,
        pn.body as notification_message,
        pn.notification_type,
        pn.status as notification_status,

        -- Send metrics
        coalesce(sa.total_sends, 0) as total_sends,
        coalesce(sa.unique_recipients, 0) as unique_recipients,
        sa.first_send_at,
        sa.last_send_at,

        -- Open metrics
        coalesce(oa.total_opens, 0) as total_opens,
        coalesce(oa.unique_openers, 0) as unique_openers,
        


    ROUND(
        CASE
            WHEN sa.total_sends IS NULL OR sa.total_sends = 0
            THEN 0
            ELSE (CAST(oa.unique_openers AS DOUBLE) / CAST(sa.total_sends AS DOUBLE)) * 100
        END,
        2
    )

 as open_rate,
        


    CASE
        WHEN oa.unique_openers IS NULL OR oa.unique_openers = 0
        THEN 0
        ELSE CAST(oa.total_opens AS DOUBLE) / CAST(oa.unique_openers AS DOUBLE)
    END

 as avg_opens_per_opener,

        -- Response time
        oa.avg_time_to_open_seconds,
        round(coalesce(oa.avg_time_to_open_seconds, 0) / 60.0, 2) as avg_time_to_open_minutes,

        -- Engagement classification
        case
            when 


    ROUND(
        CASE
            WHEN sa.total_sends IS NULL OR sa.total_sends = 0
            THEN 0
            ELSE (CAST(oa.unique_openers AS DOUBLE) / CAST(sa.total_sends AS DOUBLE)) * 100
        END,
        2
    )

 >= 20 then 'high_engagement'
            when 


    ROUND(
        CASE
            WHEN sa.total_sends IS NULL OR sa.total_sends = 0
            THEN 0
            ELSE (CAST(oa.unique_openers AS DOUBLE) / CAST(sa.total_sends AS DOUBLE)) * 100
        END,
        2
    )

 >= 8 then 'moderate_engagement'
            when 


    ROUND(
        CASE
            WHEN sa.total_sends IS NULL OR sa.total_sends = 0
            THEN 0
            ELSE (CAST(oa.unique_openers AS DOUBLE) / CAST(sa.total_sends AS DOUBLE)) * 100
        END,
        2
    )

 > 0 then 'low_engagement'
            else 'no_engagement'
        end as engagement_tier,

        -- Timestamps
        pn.created_at

    from push_notifications pn
    left join sends_agg sa on pn.notification_id = sa.notification_id
    left join opens_agg oa on pn.notification_id = oa.notification_id
)

select * from final
  );
