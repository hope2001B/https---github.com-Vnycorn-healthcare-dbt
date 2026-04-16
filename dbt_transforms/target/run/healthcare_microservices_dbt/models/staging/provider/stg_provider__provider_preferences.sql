
  
  create view "healthcare"."dev_staging"."stg_provider__provider_preferences__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_preferences"
)

select * from source
  );
