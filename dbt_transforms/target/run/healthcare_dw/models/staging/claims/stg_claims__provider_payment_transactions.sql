
  
  create view "food_delivery"."dev_staging"."stg_claims__provider_payment_transactions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."provider_transactions"
)

select * from source
  );
