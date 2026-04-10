{{
    config(
        materialized='table',
        unique_key='push_daily_sk',
        tags=['marts', 'marketing', 'aggregates', 'push', 'daily']
    )
}}

/*
    Push Notification Daily Aggregate

    Daily push notification performance metrics.

    Grain: One row per notification per day
*/

with engagement as (
    select * from {{ ref('fct_push_engagement') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['notification_id', 'send_date']) }} as push_daily_sk,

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
        {{ safe_divide_pct("count(case when is_completed then 1 end)", "count(*)") }} as encounter_rate,
        {{ safe_divide_pct("count(case when is_opened then 1 end)", "count(case when is_completed then 1 end)") }} as open_rate,

        -- Timing
        avg(minutes_to_open) as avg_minutes_to_open,

        current_timestamp as dbt_updated_at

    from engagement
    group by notification_id, notification_title, send_date
)

select * from final


