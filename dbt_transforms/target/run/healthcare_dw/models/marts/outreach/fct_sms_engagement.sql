
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_sms_engagement__dbt_tmp"
  
    as (
      

/*
    SMS Engagement Fact

    Tracks SMS sends and responses.

    Grain: One row per SMS send with response data
*/

with sends as (
    select * from "food_delivery"."dev_staging"."stg_outreach__sms_sends"
),

responses as (
    select
        send_id,
        count(*) as response_count,
        min(received_at) as first_response_at
    from "food_delivery"."dev_staging"."stg_outreach__sms_responses"
    group by send_id
),

campaigns as (
    select
        campaign_id,
        name as name,
        status as campaign_status
    from "food_delivery"."dev_staging"."stg_outreach__sms_campaigns"
),

final as (
    select
        md5(cast(coalesce(cast(s.send_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as sms_engagement_sk,

        s.send_id,
        s.campaign_id,
        s.customer_id,

        -- Campaign context
        c.name,
        c.campaign_status,

        -- encounter status
        s.status as send_status,
        case when s.status = 'completed' then true else false end as is_completed,

        -- Engagement
        case when r.response_count > 0 then true else false end as has_response,
        coalesce(r.response_count, 0) as response_count,

        -- Timing
        r.first_response_at,
        datediff('minute', s.sent_at, r.first_response_at) as minutes_to_respond,

        -- Date dimensions
        date(s.sent_at) as send_date,
        hour(s.sent_at) as send_hour,

        -- Metadata
        s.sent_at,
        current_timestamp as dbt_updated_at

    from sends s
    left join responses r on s.send_id = r.send_id
    left join campaigns c on s.campaign_id = c.campaign_id
)

select * from final
    );
  
  