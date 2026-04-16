
  
  create view "healthcare"."dev_staging"."stg_platform__healthcare_service_fees__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."service_fees"
)

select * from source
  );
