
  
  create view "food_delivery"."dev_staging"."stg_analytics__click_events__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."click_events"
)

select * from source
  );
