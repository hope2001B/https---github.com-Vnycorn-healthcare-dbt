
  
  create view "healthcare"."dev_staging"."stg_platform__healthcare_platform_fees__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."platform_fees"
)

select * from source
  );
