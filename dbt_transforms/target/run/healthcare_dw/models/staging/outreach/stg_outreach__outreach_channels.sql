
  
  create view "food_delivery"."dev_staging"."stg_outreach__outreach_channels__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."marketing_channels"
)

select * from source
  );
