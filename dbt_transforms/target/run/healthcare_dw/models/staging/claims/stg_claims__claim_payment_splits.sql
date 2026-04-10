
  
  create view "food_delivery"."dev_staging"."stg_claims__claim_payment_splits__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."order_payment_splits"
)

select * from source
  );
