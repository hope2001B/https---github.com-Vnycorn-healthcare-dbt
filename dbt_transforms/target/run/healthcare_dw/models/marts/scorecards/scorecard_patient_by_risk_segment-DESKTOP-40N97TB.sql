
  
    
    

    create  table
      "food_delivery"."dev_marts"."scorecard_patient_by_risk_segment__dbt_tmp"
  
    as (
      

/*
    Scorecard: patient by Segment

    Aggregated metrics per patient value segment showing health,
    engagement, and monetization for each cohort.

    Grain: One row per patient segment
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where status not in ('cancelled', 'failed')
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

clv as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_health_outcomes"
),

patient_metrics as (
    select
        customer_id,
        count(*) as total_encounters,
        sum(total_amount) as total_spend,
        avg(total_amount) as avg_encounter_value,
        datediff('day', max(created_at), current_timestamp) as days_since_last_order,
        count(case when created_at >= current_timestamp - interval '30' day then 1 end) as encounters_last_30d
    from encounters
    group by customer_id
),

patient_segmented as (
    select
        cm.*,
        
CASE
        -- High Utilizer: Frequent visits, high claims, recently active
        WHEN cm.total_encounters >= 20
             AND cm.total_spend >= 5000.0
             AND cm.days_since_last_order <= 14
        THEN 'high_utilizer'

        -- Chronic Managed: Regular visits for ongoing care
        WHEN cm.total_encounters >= 10
             AND cm.total_spend >= 2000.0
             AND cm.days_since_last_order <= 30
        THEN 'chronic_managed'

        -- Lapsing: Previously active, now showing care gap
        WHEN cm.total_encounters >= 10
             AND cm.days_since_last_order BETWEEN 45 AND 90
        THEN 'lapsing'

        -- Inactive: No recent visits (dropout/readmission risk)
        WHEN cm.days_since_last_order > 90
        THEN 'inactive'

        -- Preventive: Some visits, recently engaged
        WHEN cm.total_encounters >= 3 AND cm.days_since_last_order <= 30
        THEN 'preventive'

        -- New Patient: Limited history
        WHEN cm.total_encounters < 3
        THEN 'new_patient'

        ELSE 'occasional'
    END

 as value_segment,
        coalesce(clv.predicted_ltv, 0) as predicted_ltv,
        coalesce(clv.churn_probability, 0) as churn_probability
    from patient_metrics cm
    left join clv on cm.customer_id = clv.customer_id
),

final as (
    select
        value_segment,
        count(*) as customer_count,
        round(avg(total_encounters), 1) as avg_total_encounters,
        round(avg(total_spend), 2) as avg_total_spend,
        round(avg(avg_encounter_value), 2) as avg_encounter_value,
        round(avg(days_since_last_order), 0) as avg_days_since_last_encounter,
        round(avg(encounters_last_30d), 1) as avg_encounters_last_30d,
        round(avg(predicted_ltv), 2) as avg_predicted_ltv,
        round(avg(churn_probability), 4) as avg_churn_probability,
        round(sum(total_spend), 2) as total_segment_revenue,
        round(sum(predicted_ltv), 2) as total_segment_ltv,
        round(


    CASE
        WHEN (select sum(total_spend) from patient_metrics) IS NULL OR (select sum(total_spend) from patient_metrics) = 0
        THEN 0
        ELSE CAST(sum(total_spend) AS DOUBLE) / CAST((select sum(total_spend) from patient_metrics) AS DOUBLE)
    END

 * 100, 2) as revenue_share_pct,

        current_timestamp as dbt_updated_at

    from patient_segmented
    group by value_segment
)

select * from final
    );
  
  