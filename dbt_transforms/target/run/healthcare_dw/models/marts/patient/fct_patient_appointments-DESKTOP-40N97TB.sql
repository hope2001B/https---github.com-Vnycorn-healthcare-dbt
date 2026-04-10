
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_patient_appointments__dbt_tmp"
  
    as (
      

/*
    patient encounters Fact

    encounter activity from the patient perspective with behavioral context.

    Grain: One row per patient per encounter
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select
        customer_id,
        first_name || ' ' || last_name as patient_name,
        account_status,
        created_at as registration_date
    from "food_delivery"."dev_staging"."stg_patient__patients"
),

ratings as (
    select
        order_id,
        customer_id,
        overall_rating,
        overall_rating,
        overall_rating,
        overall_rating
    from "food_delivery"."dev_staging"."stg_provider__provider_ratings"
),

patient_encounter_sequence as (
    select
        order_id,
        customer_id,
        row_number() over (partition by customer_id order by created_at) as encounter_sequence_number,
        lag(created_at) over (partition by customer_id order by created_at) as previous_encounter_at,
        created_at
    from encounters
    where status not in ('cancelled', 'failed')
),

final as (
    select
        md5(cast(coalesce(cast(o.order_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(o.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_encounter_sk,

        o.order_id,
        o.customer_id,
        o.restaurant_id,

        -- patient context
        c.patient_name,
        c.account_status,

        -- encounter details
        o.status as status,
        null::numeric,
        o.total_amount,
        o.discount_amount,
        o.appointment_type,
        o.insurance_plan_code,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Sequence
        seq.encounter_sequence_number,
        case when seq.encounter_sequence_number = 1 then true else false end as is_first_encounter,
        datediff('day', seq.previous_encounter_at, o.created_at) as days_since_previous_encounter,

        -- patient tenure at time of encounter
        datediff('day', c.registration_date, o.created_at) as days_since_registration,

        -- Ratings
        r.overall_rating,
        r.overall_rating,
        r.overall_rating,
        r.overall_rating,
        case when r.overall_rating is not null then true else false end as has_rating,

        -- Flags
        case when o.discount_amount > 0 then true else false end as used_insurance_plan,
        case when o.status in ('completed', 'completed') then true else false end as is_successful,

        -- Date dimensions
        date(o.created_at) as encounter_date,
        hour(o.created_at) as encounter_hour,
        dayofweek(o.created_at) as encounter_day_of_week,

        -- Metadata
        o.created_at as encountered_at,
        current_timestamp as dbt_updated_at

    from encounters o
    left join patients c on o.customer_id = c.customer_id
    left join ratings r on o.order_id = r.order_id and o.customer_id = r.customer_id
    left join patient_encounter_sequence seq on o.order_id = seq.order_id
)

select * from final
    );
  
  