
  
  create view "food_delivery"."dev_intermediate"."int_appointments__insurance_subscription_analysis__dbt_tmp" as (
    

/*
    Subscription Encounter Analysis
    Analyzes encounters for subscription patients including subscription
    tier benefits and the financial impact of insurance coverage.
    Grain: One row per encounter
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patient_subscriptions as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_insurance_subscriptions"
),

-- Get most recent active subscription per patient
patient_active_sub as (
    select
        subscription_id,
        customer_id,
        plan_id,
        insurance_type,
        coverage_level,
        subscriber_name,
        subscriber_relationship,
        deductible_amount,
        deductible_met,
        out_of_pocket_max,
        out_of_pocket_met,
        copay_amount,
        coinsurance_rate,
        coverage_start_date,
        coverage_end_date,
        is_active,
        is_primary,
        created_at,
        row_number() over (
            partition by customer_id
            order by created_at desc
        ) as rn
    from patient_subscriptions
),

final as (
    select
        -- encounter identifiers
        o.appointment_id,
        o.order_id,
        o.customer_id,
        o.restaurant_id,
        o.driver_id,
        o.status                                as encounter_status,
        o.encounter_type,
        o.channel,

        -- Subscription linkage
        cas.subscription_id,
        cas.plan_id                             as subscription_plan_id,
        cas.insurance_type                      as subscription_tier,  -- fixed: was plan_name (doesn't exist)
        cas.coverage_level,
        cas.is_active                           as subscription_is_active,
        cast(null as varchar)                   as subscription_status, -- fixed: was status (doesn't exist)
        cas.coverage_start_date                 as subscription_start_date,
        cas.coverage_end_date                   as subscription_end_date,

        -- Insurance coverage details
        cas.deductible_amount,
        cas.deductible_met,
        cas.out_of_pocket_max,
        cas.out_of_pocket_met,
        cas.copay_amount,
        cas.coinsurance_rate,

        -- Encounter financials
        o.adjustment_amount,
        o.total_amount,
        o.discount_amount,
        cast(null as numeric)                   as tip_amount,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Subscription benefit indicators
        case when o.total_amount = 0
            then true else false end            as has_free_encounter,
        o.discount_amount                       as subscription_discount,
        cas.copay_amount                        as expected_copay,

        -- fixed: removed som (sub_encounter_metrics) join — restaurant_id doesn't exist
        -- in subscriptions table; replaced with nulls
        cast(null as integer)                   as total_subscription_encounters,
        cast(null as varchar)                   as subscription_frequency,

        -- Flags
        case
            when cas.customer_id is not null and cas.is_active = true then 'subscriber_encounter'
            when cas.customer_id is not null then 'subscriber_non_active'
            else 'non_subscriber'
        end as subscription_encounter_type,

        -- Timestamps
        o.appointment_at                        as encounter_created_at,
        date(o.appointment_at)                  as encounter_date

    from encounters o
    left join patient_active_sub cas
        on o.customer_id = cas.customer_id      -- fixed: was 1=0 (always false join)
        and cas.rn = 1
)

select * from final
  );
