
  
  create view "healthcare"."dev_staging"."stg_claims__claim_transaction_attempts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."transaction_attempts"
)

select * from source
  );
