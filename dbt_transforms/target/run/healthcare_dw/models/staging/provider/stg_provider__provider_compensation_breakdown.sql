
  
  create view "food_delivery"."dev_staging"."stg_provider__provider_compensation_breakdown__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_DRIVER"."driver_adjustments"
)

select * from source
  );
