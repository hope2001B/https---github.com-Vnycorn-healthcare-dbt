
  
  create view "food_delivery"."dev_intermediate"."int_appointments__device_analysis__dbt_tmp" as (
    

/*
    encounters by Device and App Version

    Analyzes encounters by the patient's device type, platform, and app
    version to support device-specific optimization and troubleshooting.

    Grain: One row per encounter
*/

with encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patient_devices as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_devices"
),

patient_sessions as (
    select * from "food_delivery"."dev_staging"."stg_patient__patient_logins"
),

-- Get the most recent device per patient before or at encounter time
patient_latest_device as (
    select
        customer_id,
        device_id,
        device_type,
        device_model,
        os_version,
        app_version,
        is_push_enabled,
        last_active_at,
        row_number() over (
            partition by customer_id
            order by last_active_at desc
        ) as rn
    from patient_devices
),

-- Get session closest to encounter placement
encounter_sessions as (
    select
        sd.customer_id,
        sd.session_id,
        sd.device_id as session_device_id,
        sd.started_at as session_start_at,
        sd.duration_seconds as session_duration_seconds,
        sd.page_views as session_page_views,
        row_number() over (
            partition by sd.customer_id, date(sd.started_at)
            order by sd.started_at desc
        ) as rn
    from patient_sessions sd
),

final as (
    select
        -- encounter identifiers
        o.order_id,
        o.customer_id,
        o.restaurant_id,
        o.encounter_type,
        o.channel,
        o.status as encounter_status,

        -- Device details (from patient device registry)
        cd.device_id,
        cd.device_type,
        cd.device_model,
        cd.os_version,
        cd.app_version,
        cd.is_push_enabled as device_push_enabled,

        -- Platform classification
        case
            when lower(cd.device_type) like '%ios%' or lower(cd.device_type) like '%iphone%' then 'iOS'
            when lower(cd.device_type) like '%android%' then 'Android'
            when lower(cd.device_type) like '%web%' or lower(cd.device_type) like '%desktop%' then 'Web'
            else coalesce(cd.device_type, 'unknown')
        end as platform_category,

        -- Session context
        os.session_id,
        os.session_device_id,
        os.session_duration_seconds,
        os.session_page_views,

        -- App version recency
        case
            when cd.app_version is null then 'unknown'
            else cd.app_version
        end as effective_app_version,

        -- Device age classification
        case
            when cd.last_active_at is null then 'unknown'
            when datediff('day', cd.last_active_at, o.appointment_at) <= 1 then 'active_device'
            when datediff('day', cd.last_active_at, o.appointment_at) <= 7 then 'recent_device'
            when datediff('day', cd.last_active_at, o.appointment_at) <= 30 then 'occasional_device'
            else 'inactive_device'
        end as device_activity_category,

        -- Financial context
        o.total_amount,
        
CASE
        WHEN o.total_amount IS NULL THEN 'unknown'
        WHEN o.total_amount >= 5000.0 THEN 'premium'
        WHEN o.total_amount >= 1000.0 THEN 'high'
        WHEN o.total_amount >= 500.0 THEN 'medium'
        WHEN o.total_amount >= 100.0 THEN 'low'
        ELSE 'small'
    END

 as claim_value_tier,

        -- Timestamps
        o.appointment_at as encounter_created_at,
        date(o.appointment_at) as encounter_date,
        extract(hour from o.appointment_at) as encounter_hour

    from encounters o
    left join patient_latest_device cd on 1=0 and cd.rn = 1
    left join encounter_sessions os
        on 1=0
        and date(o.appointment_at) = date(os.session_start_at)
        and os.rn = 1
)

select * from final
  );
