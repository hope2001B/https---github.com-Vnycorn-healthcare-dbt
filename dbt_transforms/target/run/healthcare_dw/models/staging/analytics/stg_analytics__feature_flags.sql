
  
  create view "food_delivery"."dev_staging"."stg_analytics__feature_flags__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_ANALYTICS"."feature_flags"
)

select * from source
  );
