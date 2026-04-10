
  
  create view "food_delivery"."dev_staging"."stg_provider__provider_profiles__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_DRIVER"."driver_applications"
)

select * from source
  );
