
  
  create view "food_delivery"."dev_staging"."stg_provider__providers_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_DRIVER"."drivers_hist"
)

select * from source
  );
