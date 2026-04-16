
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_conversions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_conversions"
),
renamed as (
    select
        conversion_id,
        click_id,
        customer_id          as patient_id,
        order_id             as appointment_id,
        conversion_type,
        conversion_value,
        attributed_to_campaign,
        timestamp
    from source
)

select * from renamed
  );
