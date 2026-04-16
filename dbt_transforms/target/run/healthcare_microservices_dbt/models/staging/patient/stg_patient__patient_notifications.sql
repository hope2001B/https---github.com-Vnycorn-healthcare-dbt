
  
  create view "healthcare"."dev_staging"."stg_patient__patient_notifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_notifications"
),
renamed as (
    select
        event_id,
        customer_id          as patient_id,
        notification_type,
        channel,
        delivered,
        opened,
        event_timestamp,
        notification_id,
        title,
        message,
        action_url,
        metadata,
        is_read,
        read_at,
        is_sent,
        sent_at,
        created_at
    from source
)

select * from renamed
  );
