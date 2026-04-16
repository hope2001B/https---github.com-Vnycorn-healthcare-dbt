
  
  create view "healthcare"."dev_staging"."stg_provider__provider_practice_locations__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_locations"
)

select * from source
  );
