
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_impressions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_impressions"
),
renamed as (
    select
        creative_id,
        impression_id,
        customer_id          as patient_id,
        channel,
        timestamp,
        impression_cost,
        platform,
        placement
    from source
)

select * from renamed
  );
