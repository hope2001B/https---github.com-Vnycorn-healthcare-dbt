
  
  create view "food_delivery"."dev_staging"."stg_claims__claim_settlements__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payment_settlements"
)

select * from source
  );
