
  
  create view "food_delivery"."dev_intermediate"."int_agg__patients_daily__dbt_tmp" as (
    

/*
    Daily patient Aggregation

    Tracks daily patient activity including active patients, new patient
    acquisition, encounters per patient, and spending patterns. Foundation for
    patient health monitoring and engagement tracking.

    Grain: One row per day
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

daily_encounter_activity as (
    select
        date(o.created_at) as activity_date,

        -- Active patient counts
        count(distinct o.customer_id) as active_patients,
        count(distinct case when o.status = 'completed' then o.customer_id end) as patients_with_completed_encounters,

        -- encounter metrics per patient
        count(distinct o.order_id) as total_encounters,
        


    CASE
        WHEN count(distinct o.customer_id) IS NULL OR count(distinct o.customer_id) = 0
        THEN 0
        ELSE CAST(count(distinct o.order_id) AS DOUBLE) / CAST(count(distinct o.customer_id) AS DOUBLE)
    END

 as avg_encounters_per_patient,

        -- Revenue per patient
        coalesce(sum(o.total_amount), 0) as total_revenue,
        


    CASE
        WHEN count(distinct o.customer_id) IS NULL OR count(distinct o.customer_id) = 0
        THEN 0
        ELSE CAST(sum(o.total_amount) AS DOUBLE) / CAST(count(distinct o.customer_id) AS DOUBLE)
    END

 as avg_revenue_per_patient,
        


    CASE
        WHEN count(distinct o.order_id) IS NULL OR count(distinct o.order_id) = 0
        THEN 0
        ELSE CAST(sum(o.total_amount) AS DOUBLE) / CAST(count(distinct o.order_id) AS DOUBLE)
    END

 as avg_encounter_value,

        -- Spending distribution
        min(o.total_amount) as min_encounter_value,
        max(o.total_amount) as max_encounter_value,

        -- Tip behavior
        count(distinct case when null::numeric > 0 then o.customer_id end) as patients_who_tipped,
        


    ROUND(
        CASE
            WHEN count(distinct o.customer_id) IS NULL OR count(distinct o.customer_id) = 0
            THEN 0
            ELSE (CAST(count(distinct case when null::numeric > 0 then o.customer_id end) AS DOUBLE) / CAST(count(distinct o.customer_id) AS DOUBLE)) * 100
        END,
        2
    )

 as tipping_rate_pct,

        -- Discount usage
        count(distinct case when o.discount_amount > 0 then o.customer_id end) as patients_with_discounts,

        -- Channel preference
        count(distinct case when o.appointment_type = 'mobile_app' then o.customer_id end) as mobile_patients,
        count(distinct case when o.appointment_type = 'web' then o.customer_id end) as web_patients

    from encounters o
    group by date(o.created_at)
),

daily_new_patients as (
    select
        date(created_at) as signup_date,
        count(distinct customer_id) as new_patients
    from patients
    group by date(created_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(dao.activity_date AS VARCHAR), '_NULL_')
    )

 as daily_patients_key,
        dao.activity_date,
        extract(year from dao.activity_date) as activity_year,
        extract(month from dao.activity_date) as activity_month,
        extract(dow from dao.activity_date) as day_of_week,
        dayname(dao.activity_date) as day_name,

        -- patient counts
        dao.active_patients,
        dao.patients_with_completed_encounters,
        coalesce(dnc.new_patients, 0) as new_patients,

        -- encounter metrics
        dao.total_encounters,
        round(dao.avg_encounters_per_patient, 2) as avg_encounters_per_patient,

        -- Revenue metrics
        dao.total_revenue,
        round(dao.avg_revenue_per_patient, 2) as avg_revenue_per_patient,
        round(dao.avg_encounter_value, 2) as avg_encounter_value,
        dao.min_encounter_value,
        dao.max_encounter_value,

        -- Tipping
        dao.patients_who_tipped,
        dao.tipping_rate_pct,

        -- Discounts
        dao.patients_with_discounts,

        -- Channel
        dao.mobile_patients,
        dao.web_patients

    from daily_encounter_activity dao
    left join daily_new_patients dnc
        on dao.activity_date = dnc.signup_date
)

select * from final
  );
