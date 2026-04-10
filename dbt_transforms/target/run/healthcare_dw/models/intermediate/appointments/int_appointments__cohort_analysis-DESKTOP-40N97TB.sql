
  
  create view "food_delivery"."dev_intermediate"."int_appointments__cohort_analysis__dbt_tmp" as (
    

/*
    encounter Cohort Analysis

    Prepares encounters for cohort-based analysis by computing each patient's
    first encounter date, cohort month, and months/weeks since first encounter.
    Enables retention curves, cohort revenue analysis, and lifecycle tracking.

    Grain: One row per encounter
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

-- Determine each patient's cohort (first encounter date)
patient_cohort as (
    select
        customer_id,
        min(created_at) as first_encounter_at,
        date_trunc('month', min(created_at)) as cohort_month,
        date_trunc('week', min(created_at)) as cohort_week,
        count(*) as lifetime_encounter_count,
        sum(total_amount) as lifetime_total_spend
    from encounters
    group by customer_id
),

-- encounter sequence per patient
encounter_sequence as (
    select
        order_id,
        customer_id,
        row_number() over (
            partition by customer_id
            order by created_at asc
        ) as encounter_sequence_number,
        count(*) over (
            partition by customer_id
        ) as patient_total_encounters
    from encounters
),

final as (
    select
        -- encounter identifiers
        o.order_id,
        o.customer_id,
        o.restaurant_id,
        o.null::integer,
        o.status as status,

        -- Cohort assignment
        cc.cohort_month,
        cc.cohort_week,
        strftime(cc.cohort_month, '%Y-%m') as cohort_label,
        cc.first_encounter_at as patient_first_encounter_at,

        -- Period since cohort
        datediff('month', cc.cohort_month, date_trunc('month', o.created_at)) as months_since_first_encounter,
        datediff('week', cc.cohort_week, date_trunc('week', o.created_at)) as weeks_since_first_encounter,
        datediff('day', cc.first_encounter_at, o.created_at) as days_since_first_encounter,

        -- encounter sequence
        os.encounter_sequence_number,
        os.patient_total_encounters,

        -- Lifecycle stage
        case
            when os.encounter_sequence_number = 1 then 'new'
            when datediff('month', cc.cohort_month, date_trunc('month', o.created_at)) <= 1 then 'activated'
            when datediff('month', cc.cohort_month, date_trunc('month', o.created_at)) <= 3 then 'growing'
            when datediff('month', cc.cohort_month, date_trunc('month', o.created_at)) <= 6 then 'established'
            else 'mature'
        end as patient_lifecycle_stage,

        -- patient context
        c.account_status as patient_account_status,
        c.created_at as patient_created_at,

        -- Lifetime metrics
        cc.lifetime_encounter_count,
        cc.lifetime_total_spend,
        


    CASE
        WHEN cc.lifetime_encounter_count IS NULL OR cc.lifetime_encounter_count = 0
        THEN 0
        ELSE CAST(cc.lifetime_total_spend AS DOUBLE) / CAST(cc.lifetime_encounter_count AS DOUBLE)
    END

 as patient_avg_encounter_value,

        -- encounter financials
        o.total_amount,
        null::numeric,
        o.discount_amount,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Period aggregation helpers
        date_trunc('month', o.created_at) as encounter_month,
        date_trunc('week', o.created_at) as encounter_week,

        -- Timestamps
        o.created_at as appointment_at,
        date(o.created_at) as encounter_date

    from encounters o
    left join patient_cohort cc on o.customer_id = cc.customer_id
    left join encounter_sequence os on o.order_id = os.order_id
    left join patients c on o.customer_id = c.customer_id
)

select * from final
  );
