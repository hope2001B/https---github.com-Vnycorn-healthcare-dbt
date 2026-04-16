
  
  create view "healthcare"."dev_intermediate"."int_referrals__referral_attempts__dbt_tmp" as (
    

/*
    Encounter Attempts Analysis
    Since stg_appointments__appointments has no separate attempts table,
    this models each appointment as a single attempt.
    Grain: One row per appointment
*/

with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

providers as (
    select * from "healthcare"."dev_staging"."stg_provider__providers"
),

final as (
    select
        -- identifiers
        o.appointment_id,
        o.appointment_id,
        o.provider_id,
        o.patient_id,
        o.facility_id,

        -- attempt details (mapped from appointment fields)
        1                           as attempt_number,       -- fixed: was da.cast(null as integer) — broken syntax
        o.status                    as attempt_status,
        cast(null as varchar)       as failure_reason,
        cast(null as varchar)       as attempt_notes,
        o.appointment_at            as attempt_timestamp,

        -- attempt context (single attempt per appointment)
        1                           as total_attempts,
        0                           as failed_attempts,
        case when o.status = 'completed' then 1 else 0 end as successful_attempts,

        -- always the final attempt
        true                        as is_final_attempt,

        case when o.status = 'completed' then true else false end as is_successful,

        -- attempt category
        'first_attempt'             as attempt_category,     -- fixed: was broken cast syntax

        -- encounter context
        o.status                    as encounter_status,
        o.distance_miles,
        o.estimated_duration_minutes,
        o.actual_duration_minutes,
        o.appointment_at,

        -- provider context
        dr.first_name               as provider_first_name,
        dr.last_name                as provider_last_name,
        dr.provider_type,
        cast(null as numeric)       as provider_rating,
        dr.total_encounters         as provider_total_encounters,  -- fixed: was total_orders

        -- encounter financials
        o.total_amount,
        o.encounter_type,

        extract(hour from o.appointment_at) as attempt_hour,
        o.created_at                as encounter_created_at

    from encounters o
    left join providers dr on o.provider_id = dr.provider_id
)

select * from final
  );
