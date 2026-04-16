
  
  create view "healthcare"."dev_staging"."stg_provider__vehicle_types__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."vehicle_inspections"
)

select * from source
  );
