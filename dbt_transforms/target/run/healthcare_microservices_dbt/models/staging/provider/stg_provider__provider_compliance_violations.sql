
  
  create view "healthcare"."dev_staging"."stg_provider__provider_compliance_violations__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_violations"
)

select * from source
  );
