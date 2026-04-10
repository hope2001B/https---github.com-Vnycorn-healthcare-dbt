
  
  create view "food_delivery"."dev_staging"."stg_provider__provider_background_checks__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_DRIVER"."driver_background_checks"
)

select * from source
  );
