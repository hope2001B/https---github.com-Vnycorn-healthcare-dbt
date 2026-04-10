
  
  create view "food_delivery"."dev_staging"."stg_claims__claim_fraud_reviews__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."fraud_reviews"
)

select * from source
  );
