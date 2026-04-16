
  
  create view "healthcare"."dev_staging"."stg_provider__provider_incentive_tiers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."incentive_tiers"
)

select * from source
  );
