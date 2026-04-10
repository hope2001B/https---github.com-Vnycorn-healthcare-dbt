
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_channel_monthly__dbt_tmp"
  
    as (
      

/*
    Channel Monthly Aggregate

    Monthly rollup of marketing channel performance.

    Grain: One row per channel per month
*/

with daily as (
    select * from "food_delivery"."dev_marts"."agg_channel_daily"
),

final as (
    select
        md5(cast(coalesce(cast(channel_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(date_trunc('month', metric_date) as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as channel_monthly_sk,

        channel_id,
        date_trunc('month', metric_date)::date as month_start_date,
        extract(year from metric_date) as metric_year,
        extract(month from metric_date) as metric_month,

        -- Attribution metrics
        sum(attributed_orders) as attributed_orders,
        sum(attributed_revenue) as attributed_revenue,
        sum(attributed_new_customers) as attributed_new_customers,

        -- Cost
        sum(channel_cost) as total_cost,

        -- Efficiency
        


    CASE
        WHEN sum(channel_cost) IS NULL OR sum(channel_cost) = 0
        THEN 0
        ELSE CAST(sum(attributed_revenue) AS DOUBLE) / CAST(sum(channel_cost) AS DOUBLE)
    END

 as roas,
        


    CASE
        WHEN sum(attributed_orders) IS NULL OR sum(attributed_orders) = 0
        THEN 0
        ELSE CAST(sum(channel_cost) AS DOUBLE) / CAST(sum(attributed_orders) AS DOUBLE)
    END

 as cost_per_encounter,
        


    CASE
        WHEN sum(attributed_new_customers) IS NULL OR sum(attributed_new_customers) = 0
        THEN 0
        ELSE CAST(sum(channel_cost) AS DOUBLE) / CAST(sum(attributed_new_customers) AS DOUBLE)
    END

 as cost_per_new_patient,
        


    CASE
        WHEN sum(attributed_orders) IS NULL OR sum(attributed_orders) = 0
        THEN 0
        ELSE CAST(sum(attributed_revenue) AS DOUBLE) / CAST(sum(attributed_orders) AS DOUBLE)
    END

 as avg_revenue_per_encounter,

        -- Profitability
        sum(attributed_revenue) - sum(channel_cost) as net_contribution,
        


    ROUND(
        CASE
            WHEN sum(attributed_revenue) IS NULL OR sum(attributed_revenue) = 0
            THEN 0
            ELSE (CAST(sum(attributed_revenue) - sum(channel_cost) AS DOUBLE) / CAST(sum(attributed_revenue) AS DOUBLE)) * 100
        END,
        2
    )

 as margin_pct,

        -- Activity
        count(distinct metric_date) as active_days,

        current_timestamp as dbt_updated_at

    from daily
    group by
        channel_id,
        date_trunc('month', metric_date),
        extract(year from metric_date),
        extract(month from metric_date)
)

select * from final
    );
  
  