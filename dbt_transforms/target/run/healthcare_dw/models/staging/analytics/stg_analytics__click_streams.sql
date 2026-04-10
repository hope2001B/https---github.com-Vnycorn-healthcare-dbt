
  
  create view "food_delivery"."dev_staging"."stg_analytics__click_streams__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."click_streams"
)

select * from source
  );
