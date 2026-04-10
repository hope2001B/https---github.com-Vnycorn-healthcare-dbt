
  
  create view "food_delivery"."dev_intermediate"."int_outreach__attribution_analysis__dbt_tmp" as (
    

/*
    Attribution Analysis

    Combines channel attribution data with daily granularity to support
    multi-touch attribution analysis, ROAS trending, and channel mix
    optimization.

    Grain: One row per channel per date
*/

with channel_attribution as (
    select * from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
),

channels as (
    select * from "food_delivery"."dev_staging"."stg_outreach__outreach_channels"
),

-- Daily totals across all channels for share-of-spend calculations
daily_totals as (
    select
        date,
        sum(attributed_orders) as total_daily_encounters,
        sum(attributed_revenue) as total_daily_revenue,
        sum(attributed_new_customers) as total_daily_new_patients,
        sum(cost) as total_daily_cost
    from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
    group by date
),

final as (
    select
        -- Identifiers
        


    MD5(
        COALESCE(CAST(ca.attribution_id AS VARCHAR), '_NULL_')
    )

 as attribution_key,
        ca.attribution_id,
        ca.channel_id,
        ca.date as attribution_date,

        -- Raw attribution metrics
        ca.attributed_orders,
        ca.attributed_revenue,
        ca.attributed_new_customers,
        ca.cost as channel_cost,
        ca.roas,

        -- Cost efficiency
        


    CASE
        WHEN ca.attributed_orders IS NULL OR ca.attributed_orders = 0
        THEN 0
        ELSE CAST(ca.cost AS DOUBLE) / CAST(ca.attributed_orders AS DOUBLE)
    END

 as cost_per_encounter,
        


    CASE
        WHEN ca.attributed_new_customers IS NULL OR ca.attributed_new_customers = 0
        THEN 0
        ELSE CAST(ca.cost AS DOUBLE) / CAST(ca.attributed_new_customers AS DOUBLE)
    END

 as cost_per_new_patient,
        


    CASE
        WHEN ca.attributed_orders IS NULL OR ca.attributed_orders = 0
        THEN 0
        ELSE CAST(ca.attributed_revenue AS DOUBLE) / CAST(ca.attributed_orders AS DOUBLE)
    END

 as revenue_per_encounter,

        -- Profitability
        ca.attributed_revenue - ca.cost as net_contribution,
        


    ROUND(
        CASE
            WHEN ca.cost IS NULL OR ca.cost = 0
            THEN 0
            ELSE (CAST(ca.attributed_revenue - ca.cost AS DOUBLE) / CAST(ca.cost AS DOUBLE)) * 100
        END,
        2
    )

 as net_margin_pct,

        -- Channel share of daily totals
        


    ROUND(
        CASE
            WHEN dt.total_daily_encounters IS NULL OR dt.total_daily_encounters = 0
            THEN 0
            ELSE (CAST(ca.attributed_orders AS DOUBLE) / CAST(dt.total_daily_encounters AS DOUBLE)) * 100
        END,
        2
    )

 as encounter_share_pct,
        


    ROUND(
        CASE
            WHEN dt.total_daily_revenue IS NULL OR dt.total_daily_revenue = 0
            THEN 0
            ELSE (CAST(ca.attributed_revenue AS DOUBLE) / CAST(dt.total_daily_revenue AS DOUBLE)) * 100
        END,
        2
    )

 as revenue_share_pct,
        


    ROUND(
        CASE
            WHEN dt.total_daily_cost IS NULL OR dt.total_daily_cost = 0
            THEN 0
            ELSE (CAST(ca.cost AS DOUBLE) / CAST(dt.total_daily_cost AS DOUBLE)) * 100
        END,
        2
    )

 as cost_share_pct,
        


    ROUND(
        CASE
            WHEN dt.total_daily_new_patients IS NULL OR dt.total_daily_new_patients = 0
            THEN 0
            ELSE (CAST(ca.attributed_new_customers AS DOUBLE) / CAST(dt.total_daily_new_patients AS DOUBLE)) * 100
        END,
        2
    )

 as new_patient_share_pct,

        -- Efficiency classification
        case
            when ca.roas >= 5 then 'excellent'
            when ca.roas >= 3 then 'good'
            when ca.roas >= 1 then 'break_even'
            when ca.roas > 0 then 'underperforming'
            else 'no_return'
        end as roas_tier,

        -- Day-of-week patterns
        dayofweek(ca.date) as day_of_week,
        dayname(ca.date) as day_name,

        -- Timestamps
        ca.created_at

    from channel_attribution ca
    left join channels ch on ca.channel_id = ch.channel_id
    left join daily_totals dt on ca.date = dt.date
)

select * from final
  );
