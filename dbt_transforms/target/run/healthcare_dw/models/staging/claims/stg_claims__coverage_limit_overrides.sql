
  
  create view "food_delivery"."dev_staging"."stg_claims__coverage_limit_overrides__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."limit_overrides"
)

select * from source
  );
