
  
  create view "food_delivery"."dev_staging"."stg_outreach__campaign_groups__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."ad_groups"
)

select * from source
  );
