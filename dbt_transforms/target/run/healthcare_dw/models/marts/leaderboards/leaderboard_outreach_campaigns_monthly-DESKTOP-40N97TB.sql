
  
    
    

    create  table
      "food_delivery"."dev_marts"."leaderboard_outreach_campaigns_monthly__dbt_tmp"
  
    as (
      

/*
    Leaderboard: Top Campaigns Monthly

    Monthly campaign rankings by conversions, revenue, and ROAS.

    Grain: One row per campaign per month
*/

with campaigns as (
    select * from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

conversions as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions"
),

monthly_campaign_performance as (
    select
        c.attributed_to_campaign as campaign_id,
        date_trunc('month', c.timestamp) as month_start,
        count(*) as total_conversions,
        count(distinct c.customer_id) as converted_patients,
        sum(c.conversion_value) as total_conversion_value
    from conversions c
    group by c.attributed_to_campaign, date_trunc('month', c.timestamp)
),

final as (
    select
        mcp.campaign_id,
        camp.name as name,
        camp.platform as campaign_platform,
        null::varchar as campaign_status,
        mcp.month_start,
        mcp.total_conversions,
        mcp.converted_patients,
        round(mcp.total_conversion_value, 2) as total_conversion_value,
        round(camp.spent, 2) as total_campaign_spend,
        round(camp.budget, 2) as campaign_budget,

        round(


    CASE
        WHEN camp.spent IS NULL OR camp.spent = 0
        THEN 0
        ELSE CAST(mcp.total_conversion_value AS DOUBLE) / CAST(camp.spent AS DOUBLE)
    END

, 2) as roas,
        round(


    CASE
        WHEN mcp.converted_patients IS NULL OR mcp.converted_patients = 0
        THEN 0
        ELSE CAST(camp.spent AS DOUBLE) / CAST(mcp.converted_patients AS DOUBLE)
    END

, 2) as cost_per_acquisition,
        round(


    CASE
        WHEN mcp.total_conversions IS NULL OR mcp.total_conversions = 0
        THEN 0
        ELSE CAST(camp.spent AS DOUBLE) / CAST(mcp.total_conversions AS DOUBLE)
    END

, 2) as cost_per_conversion,

        row_number() over (partition by mcp.month_start order by mcp.total_conversion_value desc) as rank_by_value,
        row_number() over (partition by mcp.month_start order by mcp.total_conversions desc) as rank_by_conversions,
        row_number() over (partition by mcp.month_start order by 


    CASE
        WHEN camp.spent IS NULL OR camp.spent = 0
        THEN 0
        ELSE CAST(mcp.total_conversion_value AS DOUBLE) / CAST(camp.spent AS DOUBLE)
    END

 desc) as rank_by_roas,

        current_timestamp as dbt_updated_at

    from monthly_campaign_performance mcp
    inner join campaigns camp on mcp.campaign_id = camp.campaign_id
)

select * from final
    );
  
  