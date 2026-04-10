
  
  create view "food_delivery"."dev_intermediate"."int_referrals__enriched__dbt_tmp" as (
    



with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

providers as (
    select * from "food_delivery"."dev_staging"."stg_provider__providers"
),

patient_addresses as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_addresses"
    where is_primary = true                         -- fixed: was is_default, col is is_primary
),

facility_locations as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospital_locations"
),

encounter_ratings as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_provider_ratings"
),

enriched as (
    select
        -- encounter identifiers
        o.appointment_id,
        o.order_id,
        o.driver_id,
        o.customer_id,
        o.restaurant_id,
        o.encounter_number,

        -- distance and duration
        o.distance_miles,
        o.estimated_duration_minutes,
        o.actual_duration_minutes,

        -- encounter status and flags
        o.status                as encounter_status,
        o.encounter_type,
        o.channel,
        o.is_scheduled,
        o.platform,

        -- timestamps
        o.appointment_at,
        o.created_at            as encounter_created_at,
        o.updated_at            as encounter_updated_at,

        -- financials
        o.adjustment_amount,
        o.total_amount,
        cast(null as numeric)   as encounter_copay_amount,
        cast(null as varchar)   as currency,
        o.insurance_plan_code,
        o.discount_amount,
        cast(null as numeric)   as service_fee_amount,   -- not in source
        cast(null as numeric)   as tip_amount,           -- not in source

        -- rating info
        rt.rating_id,
        rt.overall_rating,
        rt.food_rating,
        rt.service_rating,
        rt.delivery_rating,
        rt.value_rating,
        rt.would_recommend,
        cast(null as varchar)   as rating_comment,       -- not in patient_provider_ratings
        cast(null as numeric)   as timeliness_rating,    -- not in patient_provider_ratings
        cast(null as numeric)   as professionalism_rating,
        cast(null as numeric)   as communication_rating,

        -- provider profile
        dr.first_name           as provider_first_name,
        dr.last_name            as provider_last_name,
        dr.provider_type,
        dr.is_active            as provider_status,
        dr.rating_average       as provider_rating_average,
        dr.total_encounters     as provider_total_encounters,  -- fixed: was total_orders
        dr.total_earnings       as provider_total_earnings,

        -- facility location
        rl.location_name        as facility_location_name,
        rl.city                 as facility_city,
        rl.state                as facility_state,

        -- patient address
        ca.city                 as patient_city,
        ca.state                as patient_state,

        -- calculated fields
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        case
            when o.actual_duration_minutes is not null
                and o.estimated_duration_minutes is not null
            then o.actual_duration_minutes - o.estimated_duration_minutes
            else null
        end as duration_variance_minutes,

        
CASE
        WHEN o.actual_duration_minutes IS NULL THEN 'unknown'
        WHEN o.actual_duration_minutes <= 15 THEN 'immediate'
        WHEN o.actual_duration_minutes <= 30 THEN 'routine'
        WHEN o.actual_duration_minutes <= 60 THEN 'delayed'
        ELSE 'critical_wait'
    END

 as appointment_urgency_category,

        -- distance calculation using source lat/lng from facility_locations
        
(
        3959 * 2 * ASIN(
            SQRT(
                POWER(SIN((RADIANS(rl.latitude) - RADIANS(cast(null as numeric))) / 2), 2) +
                COS(RADIANS(cast(null as numeric))) * COS(RADIANS(rl.latitude)) *
                POWER(SIN((RADIANS(rl.longitude) - RADIANS(cast(null as numeric))) / 2), 2)
            )
        )
    )

 as calculated_distance_miles

    from encounters o
    left join providers dr
        on o.driver_id = dr.driver_id
    left join encounter_ratings rt
        on o.order_id = rt.order_id
    left join facility_locations rl
        on o.restaurant_id = rl.restaurant_id
    left join patient_addresses ca
        on o.customer_id = ca.customer_id
)

select * from enriched
  );
