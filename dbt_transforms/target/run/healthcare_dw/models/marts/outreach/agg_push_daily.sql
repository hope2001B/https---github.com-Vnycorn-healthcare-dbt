
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_push_daily__dbt_tmp"
  
    as (
      

/*
    Push Notification Daily Aggregate

    Daily push notification performance metrics.

    Grain: One row per notification per day
*/

with engagement as (
    select * from "food_delivery"."dev_marts"."fct_push_engagement"
),

final as (
    select
        md5(cast(coalesce(cast(notification_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(send_date as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as push_daily_sk,

        notification_id,
        notification_title,
        send_date as metric_date,

        -- Volume
        count(*) as total_sends,
        count(case when is_completed then 1 end) as completed,
        count(case when is_opened then 1 end) as opened,
        sum(open_count) as total_opens,

        -- Unique recipients
        count(distinct customer_id) as unique_recipients,

        -- Rates
        


    ROUND(
        CASE
            WHEN count(*) IS NULL OR count(*) = 0
            THEN 0
            ELSE (CAST(count(case when is_completed then 1 end) AS DOUBLE) / CAST(count(*) AS DOUBLE)) * 100
        END,
        2
    )

 as encounter_rate,
        


    ROUND(
        CASE
            WHEN count(case when is_completed then 1 end) IS NULL OR count(case when is_completed then 1 end) = 0
            THEN 0
            ELSE (CAST(count(case when is_opened then 1 end) AS DOUBLE) / CAST(count(case when is_completed then 1 end) AS DOUBLE)) * 100
        END,
        2
    )

 as open_rate,

        -- Timing
        avg(minutes_to_open) as avg_minutes_to_open,

        current_timestamp as dbt_updated_at

    from engagement
    group by notification_id, notification_title, send_date
)

select * from final
    );
  
  