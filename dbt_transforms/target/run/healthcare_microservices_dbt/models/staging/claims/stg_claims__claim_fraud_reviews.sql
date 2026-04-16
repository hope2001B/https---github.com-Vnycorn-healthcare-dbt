
  
  create view "healthcare"."dev_staging"."stg_claims__claim_fraud_reviews__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fraud_reviews"
)

select * from source
  );
