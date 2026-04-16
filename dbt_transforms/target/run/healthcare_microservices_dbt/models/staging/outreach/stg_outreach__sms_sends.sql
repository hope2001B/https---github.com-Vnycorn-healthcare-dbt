
  
  create view "healthcare"."dev_staging"."stg_outreach__sms_sends__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."sms_sends"
),
renamed as (
    select
        send_id,
        campaign_id,
        customer_id          as patient_id,
        phone_number,
        status,
        sent_at,
        delivered_at,
        cost
    from source
)

select * from renamed
  );
