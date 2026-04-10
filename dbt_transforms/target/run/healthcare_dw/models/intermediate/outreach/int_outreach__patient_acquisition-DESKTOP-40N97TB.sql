
  
  create view "food_delivery"."dev_intermediate"."int_outreach__patient_acquisition__dbt_tmp" as (
    

/*
    patient Acquisition by Channel

    Tracks how patients were acquired by linking first conversions to
    marketing channels and campaigns. Measures acquisition cost, first-encounter
    value, and channel-level acquisition volume.

    Grain: One row per acquired patient
*/

with patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

-- Identify each patient's first encounter
first_encounters as (
    select
        customer_id,
        order_id as first_encounter_id,
        total_amount as first_encounter_value,
        insurance_plan_code as first_encounter_promo,
        discount_amount as first_encounter_discount,
        created_at as first_encounter_at,
        row_number() over (partition by customer_id order by event_timestamp) as rn
    from encounters
    where status != 'cancelled'
),

first_encounter_only as (
    select * from first_encounters where rn = 1
),

-- Find the first ad conversion per patient
first_conversion as (
    select
        customer_id,
        conversion_id,
        attributed_to_campaign as campaign_id,
        conversion_type,
        conversion_value,
        click_id,
        timestamp as conversion_at,
        row_number() over (partition by customer_id order by timestamp) as rn
    from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions"
),

first_conversion_only as (
    select * from first_conversion where rn = 1
),

-- Find the first ad impression per patient (first touch)
first_impression as (
    select
        customer_id,
        impression_id,
        creative_id,
        channel as acquisition_channel,
        platform as acquisition_platform,
        timestamp as first_impression_at,
        row_number() over (partition by customer_id order by timestamp) as rn
    from "food_delivery"."dev_staging"."stg_outreach__campaign_impressions"
),

first_impression_only as (
    select * from first_impression where rn = 1
),

-- Channel attribution for new patients
channel_new_patients as (
    select
        channel_id,
        sum(attributed_new_customers) as attributed_new_customers,
        sum(cost) as acquisition_cost
    from "food_delivery"."dev_staging"."stg_outreach__channel_attribution"
    group by channel_id
),

campaigns as (
    select * from "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns"
),

final as (
    select
        -- patient identifiers
        c.customer_id,
        


    MD5(
        COALESCE(CAST(c.customer_id AS VARCHAR), '_NULL_')
    )

 as patient_key,

        -- patient attributes
        c.first_name,
        c.last_name,
        c.email,
        c.account_status,
        c.created_at as account_created_at,
        date(c.created_at) as signup_date,

        -- Acquisition channel (first touch)
        fi.acquisition_channel,
        fi.acquisition_platform,
        fi.first_impression_at,

        -- Attributed campaign
        fc.campaign_id as acquisition_campaign_id,
        camp.name as acquisition_campaign_name,
        fc.conversion_at as acquisition_conversion_at,

        -- First encounter details
        fo.first_encounter_id,
        fo.first_encounter_value,
        fo.first_encounter_promo,
        fo.first_encounter_discount,
        fo.first_encounter_at,

        -- Was acquired via paid marketing?
        case
            when fi.impression_id is not null then true
            else false
        end as is_paid_acquisition,

        -- Was referred?
        case
            when c.referred_by_patient_id is not null then true
            else false
        end as is_referral_acquisition,
        c.referred_by_patient_id,

        -- Time to first encounter from account creation
        case
            when fo.first_encounter_at is not null
            then date_diff('hour', c.created_at, fo.first_encounter_at)
            else null
        end as hours_to_first_encounter,

        -- Time from first impression to first encounter
        case
            when fi.first_impression_at is not null and fo.first_encounter_at is not null
            then date_diff('hour', fi.first_impression_at, fo.first_encounter_at)
            else null
        end as hours_from_first_touch_to_encounter,

        -- Acquisition classification
        case
            when c.referred_by_patient_id is not null then 'referral'
            when fi.acquisition_channel is not null then fi.acquisition_channel
            else 'organic'
        end as acquisition_source

    from patients c
    left join first_encounter_only fo on c.customer_id = fo.customer_id
    left join first_conversion_only fc on c.customer_id = fc.customer_id
    left join first_impression_only fi on c.customer_id = fi.customer_id
    left join campaigns camp on fc.campaign_id = camp.campaign_id
)

select * from final
  );
