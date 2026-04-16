
  
  create view "healthcare"."dev_intermediate"."int_referrals__ratings__dbt_tmp" as (
    



with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

encounter_ratings as (
    select * from "healthcare"."dev_staging"."stg_patient__patient_provider_ratings"
),

providers as (
    select * from "healthcare"."dev_staging"."stg_provider__providers"
),

-- Provider-level rating aggregates for context
provider_rating_summary as (
    select
        dr.provider_id,
        count(distinct rt.rating_id)        as provider_total_ratings,
        avg(rt.overall_rating)              as provider_avg_overall_rating,
        avg(rt.service_rating)              as provider_avg_service_rating,
        avg(rt.delivery_rating)             as provider_avg_delivery_rating
    from encounter_ratings rt
    inner join encounters o
        on rt.appointment_id = o.appointment_id
    inner join providers dr
        on o.provider_id = dr.provider_id
    group by dr.provider_id
),

ratings_enriched as (
    select
        -- identifiers
        rt.rating_id,
        rt.appointment_id,
        rt.patient_id,
        o.provider_id,                                    -- fixed: rt has no provider_id, get from encounters
        o.facility_id,
        o.appointment_id,

        -- rating dimensions (from patient_provider_ratings actual columns)
        rt.overall_rating,
        rt.food_rating,
        rt.service_rating,
        rt.delivery_rating,
        rt.value_rating,
        rt.would_recommend,
        rt.is_anonymous,

        -- placeholders for columns not in source
        cast(null as varchar)   as rating_comment,      -- not in patient_provider_ratings
        cast(null as numeric)   as timeliness_rating,   -- not in patient_provider_ratings
        cast(null as numeric)   as professionalism_rating,
        cast(null as numeric)   as communication_rating,

        -- rating categories
        case
            when rt.overall_rating = 5 then 'excellent'
            when rt.overall_rating = 4 then 'good'
            when rt.overall_rating = 3 then 'average'
            when rt.overall_rating = 2 then 'poor'
            when rt.overall_rating = 1 then 'terrible'
            else 'unknown'
        end as overall_rating_category,

        -- average of available sub-ratings
        round(
            (coalesce(rt.service_rating, 0)
            + coalesce(rt.delivery_rating, 0)
            + coalesce(rt.value_rating, 0))
            / nullif(
                (case when rt.service_rating  is not null then 1 else 0 end
                + case when rt.delivery_rating is not null then 1 else 0 end
                + case when rt.value_rating    is not null then 1 else 0 end),
                0
            ),
            2
        ) as avg_sub_rating,

        -- rating flags
        case when rt.overall_rating >= 4 then true else false end as is_positive_rating,
        case when rt.overall_rating <= 2 then true else false end as is_negative_rating,

        -- encounter context
        o.status                            as encounter_status,
        o.distance_miles,
        o.estimated_duration_minutes,
        o.actual_duration_minutes,
        o.encounter_type,
        o.channel,
        o.total_amount,
        cast(null as numeric)               as encounter_copay_amount,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,
        o.is_scheduled,

        -- encounter time performance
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

        case
            when o.actual_duration_minutes is not null
                and o.estimated_duration_minutes is not null
            then o.actual_duration_minutes <= o.estimated_duration_minutes
            else null
        end as was_on_time,

        -- provider profile
        dr.first_name                       as provider_first_name,
        dr.last_name                        as provider_last_name,
        dr.provider_type,
        dr.rating_average                   as provider_overall_rating_avg,
        dr.total_encounters                 as provider_total_encounters,  -- fixed: was total_orders

        -- provider rating context
        drs.provider_total_ratings,
        drs.provider_avg_overall_rating,
        case
            when drs.provider_avg_overall_rating is not null
            then rt.overall_rating - drs.provider_avg_overall_rating
            else null
        end as rating_vs_provider_avg,

        -- time context
        case
            when o.appointment_at is not null
            then extract(hour from o.appointment_at)
            else null
        end as encounter_hour,

        case
            when o.appointment_at is not null
            then extract(dow from o.appointment_at) in (0, 6)
            else null
        end as is_weekend,

        -- rating timestamp
        rt.created_at                       as rating_created_at,
        o.appointment_at,

        -- time from encounter to rating
        case
            when o.appointment_at is not null and rt.created_at is not null
            then date_diff('minute', o.appointment_at, rt.created_at)
            else null
        end as encounter_to_rating_minutes

    from encounter_ratings rt
    inner join encounters o
        on rt.appointment_id = o.appointment_id
    left join providers dr
        on o.provider_id = dr.provider_id           -- fixed: join via encounters, not rt
    left join provider_rating_summary drs
        on o.provider_id = drs.provider_id          -- fixed: join via encounters, not rt
)

select * from ratings_enriched
  );
