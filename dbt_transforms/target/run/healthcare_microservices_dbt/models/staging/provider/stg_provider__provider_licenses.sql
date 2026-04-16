
  
  create view "healthcare"."dev_staging"."stg_provider__provider_licenses__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_licenses"
)

select * from source
  );
