
  
  create view "healthcare"."dev_staging"."stg_claims__claim_refunds__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_refunds"
)

select * from source
  );
