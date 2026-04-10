
  
  create view "food_delivery"."dev_staging"."stg_analytics__experiments__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."experiments"
)

select * from source
  );
