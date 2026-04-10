
  
  create view "food_delivery"."dev_staging"."stg_claims__settlement_batches__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."settlement_batches"
)

select * from source
  );
