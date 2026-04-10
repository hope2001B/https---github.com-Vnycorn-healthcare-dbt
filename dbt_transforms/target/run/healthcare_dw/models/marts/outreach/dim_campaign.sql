
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_campaign__dbt_tmp"
  
    as (
      

/*
    Campaign Dimension

    Unified campaign dimension combining ad campaigns, email campaigns,
    push notification campaigns, SMS campaigns, and insurance_planal campaigns.

    Grain: One row per campaign
*/

with ad_campaigns as (
    select
        campaign_id,
        name as name,
        platform,
        objective,
        budget,
        spent,
        status,
        start_date,
        end_date,
        created_by,
        'paid_ad' as campaign_category,
        created_at
    from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

email_campaigns as (
    select
        campaign_id,
        name as name,
        null as platform,
        null as objective,
        null as budget,
        null as spent,
        status,
        scheduled_at as start_date,
        sent_at as end_date,
        created_by,
        'email' as campaign_category,
        created_at
    from "food_delivery"."dev_staging"."stg_outreach__email_campaigns"
),

push_campaigns as (
    select
        notification_id as campaign_id,
        title as name,
        null as platform,
        null as objective,
        null as budget,
        null as spent,
        status,
        scheduled_at as start_date,
        null as end_date,
        created_by,
        'push' as campaign_category,
        created_at
    from "food_delivery"."dev_staging"."stg_outreach__push_notifications"
),

sms_campaigns as (
    select
        campaign_id,
        name as name,
        null as platform,
        null as objective,
        null::numeric as budget,
        null::numeric as spent,
        status,
        null::date as start_date,
        null::date as end_date,
        created_by,
        'sms' as campaign_category,
        created_at
    from "food_delivery"."dev_staging"."stg_outreach__sms_campaigns"
),

promo_campaigns as (
    select
        campaign_id,
        name as name,
        null as platform,
        null as objective,
        budget,
        spent,
        status,
        start_date,
        end_date,
        null as created_by,
        'insurance_plan' as campaign_category,
        created_at
    from "food_delivery"."dev_staging"."stg_insurance_plans__plan_promotions"
),

all_campaigns as (
    select * from ad_campaigns
    union all
    select * from email_campaigns
    union all
    select * from push_campaigns
    union all
    select * from sms_campaigns
    union all
    select * from promo_campaigns
),

final as (
    select
        md5(cast(coalesce(cast(campaign_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(campaign_category as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as campaign_sk,

        campaign_id,
        name,
        campaign_category,
        platform,
        objective,
        status,

        -- Budget
        coalesce(budget, 0) as budget,
        coalesce(spent, 0) as spent,
        coalesce(budget, 0) - coalesce(spent, 0) as budget_remaining,
        


    CASE
        WHEN budget IS NULL OR budget = 0
        THEN 0
        ELSE CAST(spent AS DOUBLE) / CAST(budget AS DOUBLE)
    END

 as budget_utilization_pct,

        -- Status flags
        case when status = 'active' then true else false end as is_active,
        case
            when end_date is not null and end_date < current_date then true
            else false
        end as is_completed,

        -- Dates
        start_date,
        end_date,
        case
            when start_date is not null and end_date is not null
            then date_diff('day', start_date, end_date)
            else null
        end as campaign_duration_days,

        created_by,
        created_at,
        current_timestamp as dbt_updated_at

    from all_campaigns
)

select * from final
    );
  
  