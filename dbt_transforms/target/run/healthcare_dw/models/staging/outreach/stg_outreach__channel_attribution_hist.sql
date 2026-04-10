
  
  create view "food_delivery"."dev_staging"."stg_outreach__channel_attribution_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."channel_attribution_hist"
)

select * from source
  );
