
  
  create view "healthcare"."dev_staging"."stg_claims__claim_submission_methods__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_methods"
)

select * from source
  );
