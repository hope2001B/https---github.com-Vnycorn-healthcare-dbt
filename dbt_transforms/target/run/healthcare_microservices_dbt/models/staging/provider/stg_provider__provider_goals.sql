
  
  create view "healthcare"."dev_staging"."stg_provider__provider_goals__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_goals"
)

select * from source
  );
