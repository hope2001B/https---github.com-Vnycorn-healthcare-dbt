
  
  create view "healthcare"."dev_staging"."stg_provider__provider_incentive_programs__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."incentive_programs"
)

select * from source
  );
