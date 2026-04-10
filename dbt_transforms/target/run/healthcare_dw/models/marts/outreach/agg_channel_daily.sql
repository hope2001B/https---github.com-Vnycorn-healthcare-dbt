
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_channel_daily__dbt_tmp"
  
    as (
      

/*
    Channel Daily Aggregate

    Daily performance metrics per marketing channel.

    Grain: One row per channel per day
*/

with attribution as (
    select * from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
),

final as (
    select
        md5(cast(coalesce(cast(channel_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(date as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as channel_daily_sk,

        channel_id,
        date as metric_date,

        -- Attribution metrics
        coalesce(attributed_orders, 0) as attributed_orders,
        coalesce(attributed_revenue, 0) as attributed_revenue,
        coalesce(attributed_new_customers, 0) as attributed_new_customers,

        -- Cost
        coalesce(cost, 0) as channel_cost,

        -- Efficiency
        coalesce(roas, 0) as roas,
        


    CASE
        WHEN cost IS NULL OR cost = 0
        THEN 0
        ELSE CAST(attributed_revenue AS DOUBLE) / CAST(cost AS DOUBLE)
    END

 as revenue_per_dollar_spent,
        


    CASE
        WHEN attributed_orders IS NULL OR attributed_orders = 0
        THEN 0
        ELSE CAST(cost AS DOUBLE) / CAST(attributed_orders AS DOUBLE)
    END

 as cost_per_encounter,
        


    CASE
        WHEN attributed_new_customers IS NULL OR attributed_new_customers = 0
        THEN 0
        ELSE CAST(cost AS DOUBLE) / CAST(attributed_new_customers AS DOUBLE)
    END

 as cost_per_new_patient,
        


    CASE
        WHEN attributed_orders IS NULL OR attributed_orders = 0
        THEN 0
        ELSE CAST(attributed_revenue AS DOUBLE) / CAST(attributed_orders AS DOUBLE)
    END

 as revenue_per_encounter,

        -- Profitability
        coalesce(attributed_revenue, 0) - coalesce(cost, 0) as net_contribution,

        created_at,
        current_timestamp as dbt_updated_at

    from attribution
)

select * from final
    );
  
  