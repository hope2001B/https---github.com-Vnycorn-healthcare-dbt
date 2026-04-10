
  
  create view "food_delivery"."dev_intermediate"."int_agg__patients_weekly__dbt_tmp" as (
    

/*
    Weekly patient Aggregation

    Weekly rollup of patient engagement and acquisition metrics.
    Supports cohort analysis, retention tracking, and growth reporting.

    Grain: One row per ISO week
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

weekly_encounter_activity as (
    select
        date_trunc('week', o.created_at)::date as week_start_date,
        extract(isoyear from o.created_at) as iso_year,
        extract(week from o.created_at) as iso_week_number,

        -- patient counts
        count(distinct o.customer_id) as active_patients,
        count(distinct case when o.status = 'completed' then o.customer_id end) as patients_with_completed_encounters,

        -- encounter metrics
        count(distinct o.order_id) as total_encounters,
        


    CASE
        WHEN count(distinct o.customer_id) IS NULL OR count(distinct o.customer_id) = 0
        THEN 0
        ELSE CAST(count(distinct o.order_id) AS DOUBLE) / CAST(count(distinct o.customer_id) AS DOUBLE)
    END

 as avg_encounters_per_patient,

        -- Revenue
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

        -- Repeat patients (more than one encounter in the week)
        count(distinct case
            when o.customer_id in (
                select customer_id
                from "food_delivery"."dev_staging"."stg_appointments__appointments" o2
                where date_trunc('week', o2.created_at) = date_trunc('week', o.created_at)
                group by customer_id
                having count(distinct order_id) > 1
            )
            then o.customer_id
        end) as repeat_patients,

        -- Engagement
        count(distinct case when null::numeric > 0 then o.customer_id end) as patients_who_tipped,
        count(distinct case when o.discount_amount > 0 then o.customer_id end) as patients_with_discounts,

        -- Channel
        count(distinct case when o.appointment_type = 'mobile_app' then o.customer_id end) as mobile_patients,
        count(distinct case when o.appointment_type = 'web' then o.customer_id end) as web_patients

    from encounters o
    group by
        date_trunc('week', o.created_at)::date,
        extract(isoyear from o.created_at),
        extract(week from o.created_at)
),

weekly_new_patients as (
    select
        date_trunc('week', created_at)::date as week_start_date,
        count(distinct customer_id) as new_patients
    from patients
    group by date_trunc('week', created_at)::date
),

final as (
    select
        


    MD5(
        COALESCE(CAST(woa.week_start_date AS VARCHAR), '_NULL_')
    )

 as weekly_patients_key,
        woa.week_start_date,
        woa.week_start_date + interval '6 days' as week_end_date,
        woa.iso_year,
        woa.iso_week_number,

        -- patient counts
        woa.active_patients,
        woa.patients_with_completed_encounters,
        coalesce(wnc.new_patients, 0) as new_patients,
        woa.repeat_patients,

        -- Repeat rate
        


    ROUND(
        CASE
            WHEN woa.active_patients IS NULL OR woa.active_patients = 0
            THEN 0
            ELSE (CAST(woa.repeat_patients AS DOUBLE) / CAST(woa.active_patients AS DOUBLE)) * 100
        END,
        2
    )

 as repeat_patient_rate_pct,

        -- encounter metrics
        woa.total_encounters,
        round(woa.avg_encounters_per_patient, 2) as avg_encounters_per_patient,

        -- Revenue
        woa.total_revenue,
        round(woa.avg_revenue_per_patient, 2) as avg_revenue_per_patient,
        round(woa.avg_encounter_value, 2) as avg_encounter_value,

        -- Engagement
        woa.patients_who_tipped,
        woa.patients_with_discounts,

        -- Channel
        woa.mobile_patients,
        woa.web_patients

    from weekly_encounter_activity woa
    left join weekly_new_patients wnc
        on woa.week_start_date = wnc.week_start_date
)

select * from final
  );
