
  
    
    

    create  table
      "food_delivery"."dev_marts"."scorecard_patient_health__dbt_tmp"
  
    as (
      

/*
    Scorecard: patient Health

    Composite health score for each patient based on recency, frequency,
    monetary value, and satisfaction. Used for patient success and
    retention interventions.

    Grain: One row per patient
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

encounter_ratings as (
    select * from "food_delivery"."dev_staging"."stg_provider__provider_ratings"
),

patient_encounters as (
    select
        customer_id,
        count(*) as total_encounters,
        sum(total_amount) as total_spend,
        avg(total_amount) as avg_encounter_value,
        max(created_at) as last_encounter_at,
        min(created_at) as first_encounter_at,
        datediff('day', max(created_at), current_timestamp) as days_since_last_order,
        datediff('day', min(created_at), current_timestamp) as patient_age_days,
        count(case when created_at >= current_timestamp - interval '30' day then 1 end) as encounters_last_30d,
        count(case when created_at >= current_timestamp - interval '90' day then 1 end) as encounters_last_90d
    from encounters
    group by customer_id
),

patient_ratings as (
    select
        customer_id,
        avg(overall_rating) as avg_overall_rating,
        avg(overall_rating) as avg_food_quality_rating,
        avg(overall_rating) as avg_value_rating,
        count(*) as total_ratings
    from encounter_ratings
    group by customer_id
),

scored as (
    select
        c.customer_id,
        c.first_name,
        c.last_name,
        c.account_status,
        c.created_at as patient_created_at,

        -- encounter metrics
        coalesce(co.total_encounters, 0) as total_encounters,
        coalesce(co.total_spend, 0) as total_spend,
        coalesce(co.avg_encounter_value, 0) as avg_encounter_value,
        co.last_encounter_at,
        coalesce(co.days_since_last_order, 999) as days_since_last_order,
        coalesce(co.patient_age_days, 0) as patient_age_days,
        coalesce(co.encounters_last_30d, 0) as encounters_last_30d,
        coalesce(co.encounters_last_90d, 0) as encounters_last_90d,

        -- Satisfaction
        cr.avg_overall_rating,
        cr.total_ratings,

        -- LTV
        coalesce(clv.predicted_ltv, 0) as predicted_ltv,
        coalesce(clv.ltv_segment, 'unknown') as ltv_segment,
        coalesce(clv.churn_probability, 0) as churn_probability,

        -- RFM score
        


    (
        -- Recency score (5 = most recent visit)
        CASE
            WHEN coalesce(co.days_since_last_order, 999) <= 7  THEN 5
            WHEN coalesce(co.days_since_last_order, 999) <= 14 THEN 4
            WHEN coalesce(co.days_since_last_order, 999) <= 30 THEN 3
            WHEN coalesce(co.days_since_last_order, 999) <= 60 THEN 2
            ELSE 1
        END +
        -- Frequency score (5 = highest encounter count)
        CASE
            WHEN coalesce(co.total_encounters, 0) >= 20 THEN 5
            WHEN coalesce(co.total_encounters, 0) >= 10 THEN 4
            WHEN coalesce(co.total_encounters, 0) >= 5  THEN 3
            WHEN coalesce(co.total_encounters, 0) >= 2  THEN 2
            ELSE 1
        END +
        -- Monetary score (5 = highest claims value)
        CASE
            WHEN coalesce(co.total_spend, 0) >= 5000 THEN 5
            WHEN coalesce(co.total_spend, 0) >= 2500 THEN 4
            WHEN coalesce(co.total_spend, 0) >= 1000 THEN 3
            WHEN coalesce(co.total_spend, 0) >= 500  THEN 2
            ELSE 1
        END
    )

 as rfm_score,

        -- Component scores (0-25 each, total 0-100)
        -- Recency score
        case
            when co.days_since_last_order <= 7 then 25
            when co.days_since_last_order <= 14 then 20
            when co.days_since_last_order <= 30 then 15
            when co.days_since_last_order <= 60 then 10
            when co.days_since_last_order <= 90 then 5
            else 0
        end as recency_score,

        -- Frequency score
        case
            when co.encounters_last_30d >= 8 then 25
            when co.encounters_last_30d >= 4 then 20
            when co.encounters_last_30d >= 2 then 15
            when co.encounters_last_90d >= 3 then 10
            when co.total_encounters >= 1 then 5
            else 0
        end as frequency_score,

        -- Monetary score
        case
            when co.avg_encounter_value >= 50 then 25
            when co.avg_encounter_value >= 35 then 20
            when co.avg_encounter_value >= 25 then 15
            when co.avg_encounter_value >= 15 then 10
            when co.total_spend > 0 then 5
            else 0
        end as monetary_score,

        -- Satisfaction score
        case
            when cr.avg_overall_rating >= 4.5 then 25
            when cr.avg_overall_rating >= 4.0 then 20
            when cr.avg_overall_rating >= 3.5 then 15
            when cr.avg_overall_rating >= 3.0 then 10
            when cr.avg_overall_rating is not null then 5
            else 12  -- neutral if no ratings
        end as satisfaction_score

    from patients c
    left join patient_encounters co on c.customer_id = co.customer_id
    left join patient_ratings cr on c.customer_id = cr.customer_id
    left join clv on c.customer_id = clv.customer_id
),

final as (
    select
        *,
        recency_score + frequency_score + monetary_score + satisfaction_score as health_score,
        case
            when recency_score + frequency_score + monetary_score + satisfaction_score >= 80 then 'excellent'
            when recency_score + frequency_score + monetary_score + satisfaction_score >= 60 then 'good'
            when recency_score + frequency_score + monetary_score + satisfaction_score >= 40 then 'fair'
            when recency_score + frequency_score + monetary_score + satisfaction_score >= 20 then 'at_risk'
            else 'critical'
        end as health_category,

        
CASE
        -- High Utilizer: Frequent visits, high claims, recently active
        WHEN coalesce(total_encounters, 0) >= 20
             AND coalesce(total_spend, 0) >= 5000.0
             AND coalesce(days_since_last_order, 999) <= 14
        THEN 'high_utilizer'

        -- Chronic Managed: Regular visits for ongoing care
        WHEN coalesce(total_encounters, 0) >= 10
             AND coalesce(total_spend, 0) >= 2000.0
             AND coalesce(days_since_last_order, 999) <= 30
        THEN 'chronic_managed'

        -- Lapsing: Previously active, now showing care gap
        WHEN coalesce(total_encounters, 0) >= 10
             AND coalesce(days_since_last_order, 999) BETWEEN 45 AND 90
        THEN 'lapsing'

        -- Inactive: No recent visits (dropout/readmission risk)
        WHEN coalesce(days_since_last_order, 999) > 90
        THEN 'inactive'

        -- Preventive: Some visits, recently engaged
        WHEN coalesce(total_encounters, 0) >= 3 AND coalesce(days_since_last_order, 999) <= 30
        THEN 'preventive'

        -- New Patient: Limited history
        WHEN coalesce(total_encounters, 0) < 3
        THEN 'new_patient'

        ELSE 'occasional'
    END

 as value_segment,

        current_timestamp as dbt_updated_at

    from scored
)

select * from final
    );
  
  