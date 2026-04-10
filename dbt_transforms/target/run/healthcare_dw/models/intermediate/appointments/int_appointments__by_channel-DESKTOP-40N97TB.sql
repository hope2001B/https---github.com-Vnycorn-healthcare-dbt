
  
  create view "food_delivery"."dev_intermediate"."int_appointments__by_channel__dbt_tmp" as (
    

/*
    encounters by Channel - Channel Attribution Analysis

    Analyzes encounters by their acquisition and encountering channel to understand
    channel performance, encounter value differences, and attribution patterns.

    Grain: One row per encounter
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

-- Get patient encounter sequence for channel analysis
patient_encounters as (
    select
        order_id,
        customer_id,
        row_number() over (
            partition by customer_id
            order by created_at asc
        ) as patient_encounter_number
    from encounters
),

final as (
    select
        -- encounter identifiers
        o.order_id,
        o.customer_id,
        o.restaurant_id,
        o.status as status,

        -- Channel information
        null::varchar as channel,
        o.platform,
        o.channel as effective_channel,

        -- patient context
        co.patient_encounter_number,
        case
            when co.patient_encounter_number = 1 then 'new_patient'
            when co.patient_encounter_number <= 3 then 'early_patient'
            when co.patient_encounter_number <= 10 then 'established_patient'
            else 'loyal_patient'
        end as patient_lifecycle_stage,

        -- Channel classification
        case
            when o.channel in ('ios_app', 'android_app') then 'mobile_app'
            when o.channel in ('web', 'mobile_web') then 'web'
            when o.channel = 'api' then 'api'
            else 'other'
        end as channel_group,

        -- encounter financials
        null::numeric,
        o.total_amount,
        o.discount_amount,
        o.total_amount,
        null::numeric,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Flags
        case when o.insurance_plan_code is not null then true else false end as has_insurance_plan_code,
        null::boolean,

        -- Timestamps
        o.created_at as appointment_at,
        date(o.created_at) as encounter_date,
        extract(hour from o.created_at) as encounter_hour

    from encounters o
    left join patient_encounters co on o.order_id = co.order_id
)

select * from final
  );
