
  
  create view "healthcare"."dev_staging"."stg_platform__platform_notifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."platform_notifications"
)

select * from source
  );
