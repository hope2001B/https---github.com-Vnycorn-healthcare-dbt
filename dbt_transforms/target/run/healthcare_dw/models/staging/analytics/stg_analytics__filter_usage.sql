
  
  create view "food_delivery"."dev_staging"."stg_analytics__filter_usage__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."filter_usage"
)

select * from source
  );
