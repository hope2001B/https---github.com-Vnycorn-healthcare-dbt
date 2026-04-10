
  
  create view "food_delivery"."dev_staging"."stg_platform__claim_refund_reasons__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."refund_reasons"
)

select * from source
  );
