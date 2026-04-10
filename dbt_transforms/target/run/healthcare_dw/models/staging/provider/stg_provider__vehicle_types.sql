
  
  create view "food_delivery"."dev_staging"."stg_provider__vehicle_types__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_DRIVER"."vehicle_inspections"
)

select * from source
  );
