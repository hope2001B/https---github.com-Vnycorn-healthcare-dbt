
  
  create view "healthcare"."dev_staging"."stg_provider__provider_notifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_notifications"
),
renamed as (
    select
        notification_id,
        driver_id            as provider_id,
        notification_type,
        title,
        message,
        data,
        channel,
        priority,
        status,
        sent_at,
        delivered_at,
        read_at,
        action_taken,
        created_at
    from source
)

select * from renamed
  );
