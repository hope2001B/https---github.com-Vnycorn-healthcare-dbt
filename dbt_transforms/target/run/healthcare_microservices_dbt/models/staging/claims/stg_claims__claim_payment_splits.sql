
  
  create view "healthcare"."dev_staging"."stg_claims__claim_payment_splits__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."order_payment_splits"
)

select * from source
  );
