
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_channel_attribution__dbt_tmp"
  
    as (
      

/*
    Channel Attribution Aggregate

    Lifetime attribution summary per channel with share-of-total calculations.

    Grain: One row per channel
*/

with daily as (
    select * from "food_delivery"."dev_marts"."agg_channel_daily"
),

channel_totals as (
    select
        channel_id,
        sum(attributed_orders) as total_orders,
        sum(attributed_revenue) as total_revenue,
        sum(attributed_new_customers) as total_new_patients,
        sum(channel_cost) as total_cost,
        min(metric_date) as first_attribution_date,
        max(metric_date) as last_attribution_date,
        count(distinct metric_date) as active_days
    from daily
    group by channel_id
),

overall_totals as (
    select
        sum(attributed_orders) as grand_total_encounters,
        sum(attributed_revenue) as grand_total_revenue,
        sum(attributed_new_customers) as grand_total_new_patients,
        sum(channel_cost) as grand_total_cost
    from daily
),

channel_dim as (
    select * from "food_delivery"."dev_marts"."dim_outreach_channel"
),

final as (
    select
        md5(cast(coalesce(cast(ct.channel_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as channel_attribution_sk,

        ct.channel_id,
        cd.channel_name,
        cd.channel_type,

        -- Absolute metrics
        coalesce(ct.total_orders, 0) as total_attributed_encounters,
        coalesce(ct.total_revenue, 0) as total_attributed_revenue,
        coalesce(ct.total_new_patients, 0) as total_new_patients,
        coalesce(ct.total_cost, 0) as total_cost,

        -- Share of totals
        


    ROUND(
        CASE
            WHEN ot.grand_total_encounters IS NULL OR ot.grand_total_encounters = 0
            THEN 0
            ELSE (CAST(ct.total_orders AS DOUBLE) / CAST(ot.grand_total_encounters AS DOUBLE)) * 100
        END,
        2
    )

 as encounter_share_pct,
        


    ROUND(
        CASE
            WHEN ot.grand_total_revenue IS NULL OR ot.grand_total_revenue = 0
            THEN 0
            ELSE (CAST(ct.total_revenue AS DOUBLE) / CAST(ot.grand_total_revenue AS DOUBLE)) * 100
        END,
        2
    )

 as revenue_share_pct,
        


    ROUND(
        CASE
            WHEN ot.grand_total_new_patients IS NULL OR ot.grand_total_new_patients = 0
            THEN 0
            ELSE (CAST(ct.total_new_patients AS DOUBLE) / CAST(ot.grand_total_new_patients AS DOUBLE)) * 100
        END,
        2
    )

 as new_patient_share_pct,
        


    ROUND(
        CASE
            WHEN ot.grand_total_cost IS NULL OR ot.grand_total_cost = 0
            THEN 0
            ELSE (CAST(ct.total_cost AS DOUBLE) / CAST(ot.grand_total_cost AS DOUBLE)) * 100
        END,
        2
    )

 as cost_share_pct,

        -- Efficiency
        


    CASE
        WHEN ct.total_cost IS NULL OR ct.total_cost = 0
        THEN 0
        ELSE CAST(ct.total_revenue AS DOUBLE) / CAST(ct.total_cost AS DOUBLE)
    END

 as roas,
        


    CASE
        WHEN ct.total_orders IS NULL OR ct.total_orders = 0
        THEN 0
        ELSE CAST(ct.total_cost AS DOUBLE) / CAST(ct.total_orders AS DOUBLE)
    END

 as cost_per_encounter,
        


    CASE
        WHEN ct.total_new_patients IS NULL OR ct.total_new_patients = 0
        THEN 0
        ELSE CAST(ct.total_cost AS DOUBLE) / CAST(ct.total_new_patients AS DOUBLE)
    END

 as pac,
        


    CASE
        WHEN ct.total_orders IS NULL OR ct.total_orders = 0
        THEN 0
        ELSE CAST(ct.total_revenue AS DOUBLE) / CAST(ct.total_orders AS DOUBLE)
    END

 as avg_encounter_value,

        -- Profitability
        coalesce(ct.total_revenue, 0) - coalesce(ct.total_cost, 0) as net_contribution,

        -- Time range
        ct.first_attribution_date,
        ct.last_attribution_date,
        ct.active_days,

        current_timestamp as dbt_updated_at

    from channel_totals ct
    cross join overall_totals ot
    left join channel_dim cd on ct.channel_id::VARCHAR = cd.channel_id::VARCHAR
)

select * from final
    );
  
  