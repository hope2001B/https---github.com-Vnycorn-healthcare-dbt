
  
  create view "food_delivery"."dev_staging"."stg_platform__appointment_cancellation_reasons__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."cancellation_reasons"
)

select * from source
  );
