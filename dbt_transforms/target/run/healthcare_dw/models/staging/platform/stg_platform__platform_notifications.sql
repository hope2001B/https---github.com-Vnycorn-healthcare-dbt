
  
  create view "food_delivery"."dev_staging"."stg_platform__platform_notifications__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."platform_notifications"
)

select * from source
  );
