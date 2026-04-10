
  
  create view "food_delivery"."dev_intermediate"."int_outreach__patient_reactivation__dbt_tmp" as (
    

/*
    patient Reactivation Campaign Analysis

    Identifies lapsed patients and evaluates the effectiveness of marketing
    touchpoints in bringing them back. A patient is considered lapsed if they
    had no encounters for 30+ days, and reactivated if they scheduled an encounter after
    receiving a marketing touchpoint during the lapse.

    Grain: One row per patient reactivation event
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where status != 'cancelled'
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

-- Build encounter sequences to find gaps
encounter_sequences as (
    select
        customer_id,
        order_id,
        created_at as encounter_at,
        lag(created_at) over (partition by customer_id order by created_at) as previous_encounter_at,
        row_number() over (partition by customer_id order by created_at) as null::integer
    from encounters
),

-- Identify reactivation events (encounters after 30+ day gap)
reactivation_encounters as (
    select
        customer_id,
        order_id as reactivation_encounter_id,
        encounter_at as reactivation_at,
        previous_encounter_at,
        date_diff('day', previous_encounter_at, encounter_at) as days_since_last_order,
        null::integer
    from encounter_sequences
    where previous_encounter_at is not null
      and date_diff('day', previous_encounter_at, encounter_at) >= 30
),

-- Find marketing touches during the lapse period (email)
email_touches as (
    select
        es.customer_id,
        es.campaign_id,
        es.sent_at as touch_at,
        'email' as touch_channel
    from "food_delivery"."dev_staging"."stg_outreach__email_sends" es
),

-- Push touches
push_touches as (
    select
        ps.customer_id,
        ps.notification_id as campaign_id,
        ps.sent_at as touch_at,
        'push' as touch_channel
    from "food_delivery"."dev_staging"."stg_outreach__push_sends" ps
),

-- SMS touches
sms_touches as (
    select
        ss.customer_id,
        ss.campaign_id,
        ss.sent_at as touch_at,
        'sms' as touch_channel
    from "food_delivery"."dev_staging"."stg_outreach__sms_sends" ss
),

-- Combine all marketing touches
all_touches as (
    select * from email_touches
    union all
    select * from push_touches
    union all
    select * from sms_touches
),

-- Find the last marketing touch before each reactivation
last_touch_before_reactivation as (
    select
        ro.customer_id,
        ro.reactivation_encounter_id,
        touches.campaign_id as reactivation_campaign_id,
        touches.touch_channel as reactivation_channel,
        touches.touch_at as last_touch_at,
        date_diff('day', touches.touch_at, ro.reactivation_at) as days_from_touch_to_reactivation,
        row_number() over (
            partition by ro.customer_id, ro.reactivation_encounter_id
            order by touches.touch_at desc
        ) as rn
    from reactivation_encounters ro
    inner join all_touches touches
        on ro.customer_id = touches.customer_id
        and touches.touch_at between ro.previous_encounter_at and ro.reactivation_at
),

-- Count total marketing touches during the lapse
touch_count_during_lapse as (
    select
        ro.customer_id,
        ro.reactivation_encounter_id,
        count(*) as total_touches_during_lapse,
        count(distinct touches.touch_channel) as distinct_channels_used
    from reactivation_encounters ro
    inner join all_touches touches
        on ro.customer_id = touches.customer_id
        and touches.touch_at between ro.previous_encounter_at and ro.reactivation_at
    group by ro.customer_id, ro.reactivation_encounter_id
),

reactivation_encounter_details as (
    select
        order_id,
        total_amount,
        null::numeric,
        discount_amount,
        insurance_plan_code
    from encounters
),

final as (
    select
        -- Identifiers
        


    MD5(
        COALESCE(CAST(ro.customer_id AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(ro.reactivation_encounter_id AS VARCHAR), '_NULL_')
    )

 as reactivation_key,
        ro.customer_id,
        ro.reactivation_encounter_id,

        -- Lapse details
        ro.previous_encounter_at,
        ro.reactivation_at,
        ro.days_since_last_order,
        ro.null::integer as reactivation_encounter_number,

        -- Lapse classification
        case
            when ro.days_since_last_order >= 90 then 'deeply_lapsed'
            when ro.days_since_last_order >= 60 then 'lapsed'
            when ro.days_since_last_order >= 30 then 'at_risk'
            else 'active'
        end as lapse_tier,

        -- Attributed marketing touch
        lt.reactivation_campaign_id,
        lt.reactivation_channel,
        lt.last_touch_at,
        lt.days_from_touch_to_reactivation,

        -- Touch volume during lapse
        coalesce(tc.total_touches_during_lapse, 0) as total_touches_during_lapse,
        coalesce(tc.distinct_channels_used, 0) as distinct_channels_used,

        -- Was marketing attributed?
        case
            when lt.reactivation_campaign_id is not null then true
            else false
        end as is_marketing_attributed,

        -- Reactivation encounter details
        rod.total_amount as reactivation_encounter_value,
        rod.discount_amount as reactivation_discount,
        rod.insurance_plan_code as reactivation_insurance_plan_code,
        case when rod.insurance_plan_code is not null then true else false end as used_promo_on_return

    from reactivation_encounters ro
    left join last_touch_before_reactivation lt
        on ro.customer_id = lt.customer_id
        and ro.reactivation_encounter_id = lt.reactivation_encounter_id
        and lt.rn = 1
    left join touch_count_during_lapse tc
        on ro.customer_id = tc.customer_id
        and ro.reactivation_encounter_id = tc.reactivation_encounter_id
    left join reactivation_encounter_details rod
        on ro.reactivation_encounter_id = rod.order_id
)

select * from final
  );
