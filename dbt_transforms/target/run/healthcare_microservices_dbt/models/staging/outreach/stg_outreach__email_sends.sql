
  
  create view "healthcare"."dev_staging"."stg_outreach__email_sends__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."email_sends"
),
renamed as (
    select
        send_id,
        campaign_id,
        customer_id          as patient_id,
        template_id,
        subject,
        event_timestamp,
        email_address,
        status,
        sent_at,
        delivered_at,
        bounced_at,
        bounce_reason
    from source
)

select * from renamed
  );
