
  
  create view "healthcare"."dev_staging"."stg_claims__claim_submission_types__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_method_types"
)

select * from source
  );
