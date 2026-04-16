
  
  create view "healthcare"."dev_staging"."stg_outreach__sms_responses__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."sms_responses"
),
renamed as (
    select
        response_id,
        send_id,
        customer_id          as patient_id,
        response_text,
        response_type,
        received_at
    from source
)

select * from renamed
  );
