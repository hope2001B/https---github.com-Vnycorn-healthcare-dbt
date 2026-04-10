
  
  create view "food_delivery"."dev_staging"."stg_outreach__channel_attribution__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."channel_attribution"
)

select * from source
  );
