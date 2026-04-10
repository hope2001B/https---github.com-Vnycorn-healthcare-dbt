
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_outreach_campaigns_weekly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top Campaigns Weekly

    Ranks marketing campaigns by conversions, ROAS, and spend efficiency
    per week.

    Grain: One row per campaign per week
*/

with campaigns as (
    select * from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

conversions as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions"
),

weekly_campaign_performance as (
    select
        c.attributed_to_campaign as campaign_id,
        date_trunc('week', c.timestamp) as week_start,
        count(*) as total_conversions,
        count(distinct c.customer_id) as converted_patients,
        sum(c.conversion_value) as total_conversion_value
    from conversions c
    group by c.attributed_to_campaign, date_trunc('week', c.timestamp)
),

final as (
    select
        wcp.campaign_id,
        camp.name as name,
        camp.platform as campaign_platform,
        wcp.week_start,
        wcp.total_conversions,
        wcp.converted_patients,
        round(wcp.total_conversion_value, 2) as total_conversion_value,
        round(camp.spent, 2) as total_campaign_spend,
        round(camp.budget, 2) as campaign_budget,

        -- Efficiency
        round(


    CASE
        WHEN camp.spent IS NULL OR camp.spent = 0
        THEN 0
        ELSE CAST(wcp.total_conversion_value AS DOUBLE) / CAST(camp.spent AS DOUBLE)
    END

, 2) as roas,
        round(


    CASE
        WHEN wcp.converted_patients IS NULL OR wcp.converted_patients = 0
        THEN 0
        ELSE CAST(camp.spent AS DOUBLE) / CAST(wcp.converted_patients AS DOUBLE)
    END

, 2) as cost_per_acquisition,
        round(


    CASE
        WHEN wcp.total_conversions IS NULL OR wcp.total_conversions = 0
        THEN 0
        ELSE CAST(wcp.total_conversion_value AS DOUBLE) / CAST(wcp.total_conversions AS DOUBLE)
    END

, 2) as avg_conversion_value,

        row_number() over (partition by wcp.week_start order by wcp.total_conversion_value desc) as rank_by_value,
        row_number() over (partition by wcp.week_start order by wcp.total_conversions desc) as rank_by_conversions,

        current_timestamp as dbt_updated_at

    from weekly_campaign_performance wcp
    inner join campaigns camp on wcp.campaign_id = camp.campaign_id
)

select * from final
    );
  
  