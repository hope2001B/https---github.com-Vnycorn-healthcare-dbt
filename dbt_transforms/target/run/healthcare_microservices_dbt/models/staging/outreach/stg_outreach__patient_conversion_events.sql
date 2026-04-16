
  
  create view "healthcare"."dev_staging"."stg_outreach__patient_conversion_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."conversion_events"
),
renamed as (
    select
        event_id,
        campaign_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        event_timestamp
    from source
)

select * from renamed
  );
