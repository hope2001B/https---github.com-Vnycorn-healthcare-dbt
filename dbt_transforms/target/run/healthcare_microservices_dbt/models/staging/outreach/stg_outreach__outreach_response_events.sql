
  
  create view "healthcare"."dev_staging"."stg_outreach__outreach_response_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."promo_applied_events"
),
renamed as (
    select
        event_id,
        order_id             as appointment_id,
        promo_id,
        discount_amount,
        event_timestamp
    from source
)

select * from renamed
  );
