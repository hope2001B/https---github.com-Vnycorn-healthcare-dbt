
  
  create view "healthcare"."dev_staging"."stg_patient__patient_communications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_communications"
),
renamed as (
    select
        communication_id,
        customer_id          as patient_id,
        campaign_id,
        communication_type,
        channel,
        subject,
        content,
        template_id,
        personalization_json,
        status,
        sent_at,
        delivered_at,
        opened_at,
        clicked_at,
        click_url,
        unsubscribed_at,
        created_at
    from source
)

select * from renamed
  );
