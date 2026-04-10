
  
  create view "food_delivery"."dev_staging"."stg_claims__billing_accounts__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."billing_accounts"
)

select * from source
  );
