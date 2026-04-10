
  
  create view "food_delivery"."dev_staging"."stg_analytics__attribution_events__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."attribution_events"
)

select * from source
  );
