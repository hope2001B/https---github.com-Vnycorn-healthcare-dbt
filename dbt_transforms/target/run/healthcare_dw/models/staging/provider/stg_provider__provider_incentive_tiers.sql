
  
  create view "food_delivery"."dev_staging"."stg_provider__provider_incentive_tiers__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_DRIVER"."incentive_tiers"
)

select * from source
  );
