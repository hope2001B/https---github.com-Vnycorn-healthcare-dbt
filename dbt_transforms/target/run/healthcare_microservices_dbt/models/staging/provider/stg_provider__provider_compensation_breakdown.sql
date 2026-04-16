
  
  create view "healthcare"."dev_staging"."stg_provider__provider_compensation_breakdown__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_adjustments"
)

select * from source
  );
