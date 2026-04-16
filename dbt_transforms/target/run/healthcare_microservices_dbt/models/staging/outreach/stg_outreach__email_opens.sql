
  
  create view "healthcare"."dev_staging"."stg_outreach__email_opens__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."email_opens"
),
renamed as (
    select
        open_id,
        campaign_id,
        customer_id          as patient_id,
        device_type,
        event_timestamp,
        send_id,
        email_client,
        opened_at
    from source
)

select * from renamed
  );
