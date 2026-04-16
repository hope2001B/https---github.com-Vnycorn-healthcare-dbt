
  
  create view "healthcare"."dev_staging"."stg_provider__provider_communications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_communications"
),
renamed as (
    select
        communication_id,
        driver_id            as provider_id,
        communication_type,
        direction,
        channel,
        subject,
        content,
        sender_id,
        sender_type,
        recipient_id,
        recipient_type,
        status,
        sent_at,
        read_at,
        created_at
    from source
)

select * from renamed
  );
