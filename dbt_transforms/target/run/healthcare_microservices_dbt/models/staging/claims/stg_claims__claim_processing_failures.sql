
  
  create view "healthcare"."dev_staging"."stg_claims__claim_processing_failures__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_failures"
)

select * from source
  );
