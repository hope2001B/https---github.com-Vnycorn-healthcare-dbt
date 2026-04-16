
  
  create view "healthcare"."dev_staging"."stg_provider__provider_compensation__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_earnings"
)

select * from source
  );
