
  
  create view "food_delivery"."dev_staging"."stg_platform__feature_flags__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."feature_flags"
)

select * from source
  );
