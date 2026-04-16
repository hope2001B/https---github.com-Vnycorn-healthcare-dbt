
  
  create view "healthcare"."dev_staging"."stg_platform__real_time_metrics__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."real_time_metrics"
)

select * from source
  );
