
  
  create view "food_delivery"."dev_staging"."stg_claims__claim_adjustments__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payment_adjustments"
)

select * from source
  );
