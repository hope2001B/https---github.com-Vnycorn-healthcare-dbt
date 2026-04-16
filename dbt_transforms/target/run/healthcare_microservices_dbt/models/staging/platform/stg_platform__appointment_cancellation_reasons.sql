
  
  create view "healthcare"."dev_staging"."stg_platform__appointment_cancellation_reasons__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."cancellation_reasons"
)

select * from source
  );
