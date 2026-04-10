
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_patient_acquisition_by_channel__dbt_tmp"
  
    as (
      

/*
    patient Acquisition by Channel Aggregate

    patient acquisition metrics broken down by marketing channel.

    Grain: One row per channel
*/

with channel_attribution as (
    select * from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
),

channel_dim as (
    select * from "food_delivery"."dev_marts"."dim_outreach_channel"
),

channel_metrics as (
    select
        channel_id,
        sum(attributed_new_customers) as total_new_patients,
        sum(attributed_orders) as total_attributed_encounters,
        sum(attributed_revenue) as total_attributed_revenue,
        sum(cost) as total_cost,
        avg(roas) as avg_roas,
        min(date) as first_attribution_date,
        max(date) as last_attribution_date
    from channel_attribution
    group by channel_id
),

overall_totals as (
    select
        sum(attributed_new_customers) as grand_total_new_patients,
        sum(cost) as grand_total_cost
    from channel_attribution
),

final as (
    select
        md5(cast(coalesce(cast(cm.channel_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as acquisition_channel_sk,

        cm.channel_id,
        cd.channel_name,
        cd.channel_type,

        -- Volume
        coalesce(cm.total_new_patients, 0) as total_new_patients,
        coalesce(cm.total_attributed_encounters, 0) as total_attributed_encounters,
        coalesce(cm.total_attributed_revenue, 0) as total_attributed_revenue,

        -- Cost
        coalesce(cm.total_cost, 0) as total_cost,
        


    CASE
        WHEN cm.total_new_patients IS NULL OR cm.total_new_patients = 0
        THEN 0
        ELSE CAST(cm.total_cost AS DOUBLE) / CAST(cm.total_new_patients AS DOUBLE)
    END

 as pac,

        -- Efficiency
        coalesce(cm.avg_roas, 0) as avg_roas,
        


    CASE
        WHEN cm.total_new_patients IS NULL OR cm.total_new_patients = 0
        THEN 0
        ELSE CAST(cm.total_attributed_revenue AS DOUBLE) / CAST(cm.total_new_patients AS DOUBLE)
    END

 as revenue_per_new_patient,
        


    CASE
        WHEN cm.total_new_patients IS NULL OR cm.total_new_patients = 0
        THEN 0
        ELSE CAST(cm.total_attributed_encounters AS DOUBLE) / CAST(cm.total_new_patients AS DOUBLE)
    END

 as encounters_per_new_patient,

        -- Share
        


    ROUND(
        CASE
            WHEN ot.grand_total_new_patients IS NULL OR ot.grand_total_new_patients = 0
            THEN 0
            ELSE (CAST(cm.total_new_patients AS DOUBLE) / CAST(ot.grand_total_new_patients AS DOUBLE)) * 100
        END,
        2
    )

 as patient_share_pct,
        


    ROUND(
        CASE
            WHEN ot.grand_total_cost IS NULL OR ot.grand_total_cost = 0
            THEN 0
            ELSE (CAST(cm.total_cost AS DOUBLE) / CAST(ot.grand_total_cost AS DOUBLE)) * 100
        END,
        2
    )

 as cost_share_pct,

        -- Date range
        cm.first_attribution_date,
        cm.last_attribution_date,

        current_timestamp as dbt_updated_at

    from channel_metrics cm
    cross join overall_totals ot
    left join channel_dim cd on cm.channel_id::VARCHAR = cd.channel_id::VARCHAR
)

select * from final
    );
  
  