
  
  create view "food_delivery"."dev_staging"."stg_claims__refund_reasons__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."refund_reasons"
)

select * from source
  );
