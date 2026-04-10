
  
  create view "food_delivery"."dev_staging"."stg_claims__billing_fee_structures__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."fee_structures"
)

select * from source
  );
