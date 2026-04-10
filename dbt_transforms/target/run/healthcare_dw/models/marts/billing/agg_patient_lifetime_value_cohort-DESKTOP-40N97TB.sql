
  
    
    

    create  table
      "food_delivery"."dev_marts"."agg_patient_lifetime_value_cohort__dbt_tmp"
  
    as (
      

/*
    LTV by patient Cohort

    patient lifetime value analysis segmented by acquisition cohort (month of first encounter).

    Grain: One row per cohort month per months-since-acquisition
*/

with patients as (
    select
        customer_id,
        created_at as registration_date
    from "food_delivery"."dev_staging"."stg_patient__patients"
),

encounters as (
    select
        o.order_id,
        o.customer_id,
        o.total_amount,
        null::numeric,
        o.discount_amount,
        o.created_at as encounter_date,
        date_trunc('month', c.registration_date) as cohort_month,
        datediff('month', date_trunc('month', c.registration_date), date_trunc('month', o.created_at)) as months_since_acquisition
    from "food_delivery"."dev_staging"."stg_appointments__appointments" o
    inner join patients c on o.customer_id = c.customer_id
    where o.status not in ('cancelled', 'failed')
),

cohort_sizes as (
    select
        date_trunc('month', registration_date) as cohort_month,
        count(distinct customer_id) as cohort_size
    from patients
    group by date_trunc('month', registration_date)
),

cohort_activity as (
    select
        cohort_month,
        months_since_acquisition,
        count(distinct customer_id) as active_patients,
        count(*) as total_encounters,
        sum(total_amount) as total_revenue,
        sum(coalesce(discount_amount, 0)) as total_discounts,
        sum(total_amount) - sum(coalesce(discount_amount, 0)) as net_revenue,
        


    CASE
        WHEN count(distinct customer_id) IS NULL OR count(distinct customer_id) = 0
        THEN 0
        ELSE CAST(sum(total_amount) AS DOUBLE) / CAST(count(distinct customer_id) AS DOUBLE)
    END

 as revenue_per_patient,
        


    CASE
        WHEN count(distinct customer_id) IS NULL OR count(distinct customer_id) = 0
        THEN 0
        ELSE CAST(count(*) AS DOUBLE) / CAST(count(distinct customer_id) AS DOUBLE)
    END

 as encounters_per_patient,
        


    CASE
        WHEN count(*) IS NULL OR count(*) = 0
        THEN 0
        ELSE CAST(sum(total_amount) AS DOUBLE) / CAST(count(*) AS DOUBLE)
    END

 as avg_encounter_value
    from encounters
    group by cohort_month, months_since_acquisition
),

final as (
    select
        


    MD5(
        COALESCE(CAST(ca.cohort_month AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(ca.months_since_acquisition AS VARCHAR), '_NULL_')
    )

 as cohort_ltv_sk,
        ca.cohort_month,
        ca.months_since_acquisition,
        cs.cohort_size,

        -- Activity
        ca.active_patients,
        ca.total_encounters,
        ca.total_revenue,
        ca.total_discounts,
        ca.net_revenue,

        -- Per-patient metrics
        ca.revenue_per_patient,
        ca.encounters_per_patient,
        ca.avg_encounter_value,

        -- Retention
        


    ROUND(
        CASE
            WHEN cs.cohort_size IS NULL OR cs.cohort_size = 0
            THEN 0
            ELSE (CAST(ca.active_patients AS DOUBLE) / CAST(cs.cohort_size AS DOUBLE)) * 100
        END,
        2
    )

 as retention_rate_pct,

        -- Cumulative LTV
        sum(ca.total_revenue) over (
            partition by ca.cohort_month
            order by ca.months_since_acquisition
            rows between unbounded preceding and current row
        ) as cumulative_revenue,

        


    CASE
        WHEN cs.cohort_size IS NULL OR cs.cohort_size = 0
        THEN 0
        ELSE CAST(sum(ca.total_revenue) over (partition by ca.cohort_month order by ca.months_since_acquisition rows between unbounded preceding and current row) AS DOUBLE) / CAST(cs.cohort_size AS DOUBLE)
    END

 as cumulative_ltv_per_patient,

        sum(ca.net_revenue) over (
            partition by ca.cohort_month
            order by ca.months_since_acquisition
            rows between unbounded preceding and current row
        ) as cumulative_net_revenue,

        


    CASE
        WHEN cs.cohort_size IS NULL OR cs.cohort_size = 0
        THEN 0
        ELSE CAST(sum(ca.net_revenue) over (partition by ca.cohort_month order by ca.months_since_acquisition rows between unbounded preceding and current row) AS DOUBLE) / CAST(cs.cohort_size AS DOUBLE)
    END

 as cumulative_net_ltv_per_patient,

        -- Metadata
        current_timestamp as dbt_updated_at

    from cohort_activity ca
    inner join cohort_sizes cs on ca.cohort_month = cs.cohort_month
)

select * from final
order by cohort_month, months_since_acquisition
    );
  
  