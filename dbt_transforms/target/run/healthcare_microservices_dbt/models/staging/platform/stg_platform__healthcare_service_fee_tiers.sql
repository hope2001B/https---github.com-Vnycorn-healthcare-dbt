
  
  create view "healthcare"."dev_staging"."stg_platform__healthcare_service_fee_tiers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."service_fee_tiers"
)

select * from source
  );
