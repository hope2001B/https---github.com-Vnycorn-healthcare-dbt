
  
  create view "food_delivery"."dev_staging"."stg_platform__platform_config__dbt_tmp" as (
    
with source as (
    select * from "food_delivery"."RAW_PLATFORM"."platform_notifications"
),
renamed as (
    select
        notification_id,
        notification_type,
        channel,
        recipient_type,
        null::varchar           as environment,
        null::boolean           as is_telehealth_enabled,
        null::boolean           as is_online_booking_enabled,
        null::boolean           as is_patient_portal_enabled,
        null::boolean           as is_claims_auto_processing,
        null::varchar           as ehr_system,
        null::varchar           as insurance_gateway,
        null::varchar           as payment_processor,
        null::boolean           as is_active,
        created_at,
        null::timestamp         as updated_at
    from source
)
select * from renamed
  );
