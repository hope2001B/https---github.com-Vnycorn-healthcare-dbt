
  
  create view "food_delivery"."dev_staging"."stg_outreach__campaign_conversions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."ad_conversions"
)

select * from source
  );
