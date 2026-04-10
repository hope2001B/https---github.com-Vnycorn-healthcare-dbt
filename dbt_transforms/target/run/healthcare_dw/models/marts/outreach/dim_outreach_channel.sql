
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_outreach_channel__dbt_tmp"
  
    as (
      

/*
    Marketing Channel Dimension

    Dimension table for all marketing channels with attribution and cost metadata.

    Grain: One row per marketing channel
*/

with channels as (
    select * from "food_delivery"."dev_staging"."stg_outreach__outreach_channels"
),

channel_attribution as (
    select
        channel_id,
        sum(attributed_orders) as total_attributed_encounters,
        sum(attributed_revenue) as total_attributed_revenue,
        sum(attributed_new_customers) as total_attributed_new_patients,
        sum(cost) as total_cost,
        avg(roas) as avg_roas
    from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
    group by channel_id
),

final as (
    select
        md5(cast(coalesce(cast(c.channel_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as channel_sk,

        c.channel_id,
        c.name as channel_name,
        c.cost_model as channel_type,
        c.is_active,
        null as description,

        -- Attribution metrics
        coalesce(ca.total_attributed_encounters, 0) as total_attributed_encounters,
        coalesce(ca.total_attributed_revenue, 0) as total_attributed_revenue,
        coalesce(ca.total_attributed_new_patients, 0) as total_attributed_new_patients,
        coalesce(ca.total_cost, 0) as total_cost,
        coalesce(ca.avg_roas, 0) as avg_roas,

        -- Efficiency
        


    CASE
        WHEN ca.total_cost IS NULL OR ca.total_cost = 0
        THEN 0
        ELSE CAST(ca.total_attributed_revenue AS DOUBLE) / CAST(ca.total_cost AS DOUBLE)
    END

 as revenue_per_dollar_spent,
        


    CASE
        WHEN ca.total_attributed_new_patients IS NULL OR ca.total_attributed_new_patients = 0
        THEN 0
        ELSE CAST(ca.total_cost AS DOUBLE) / CAST(ca.total_attributed_new_patients AS DOUBLE)
    END

 as cost_per_new_patient,

        c.created_at,
        current_timestamp as dbt_updated_at

    from channels c
    left join channel_attribution ca on c.channel_id::VARCHAR = ca.channel_id::VARCHAR
)

select * from final
    );
  
  