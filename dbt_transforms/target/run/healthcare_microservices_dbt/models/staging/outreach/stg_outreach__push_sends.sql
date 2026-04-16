
  
  create view "healthcare"."dev_staging"."stg_outreach__push_sends__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."push_sends"
),
renamed as (
    select
        send_id,
        customer_id          as patient_id,
        notification_id,
        title,
        delivered_at,
        event_timestamp,
        device_token,
        platform,
        status,
        sent_at,
        failed_reason
    from source
)

select * from renamed
  );
