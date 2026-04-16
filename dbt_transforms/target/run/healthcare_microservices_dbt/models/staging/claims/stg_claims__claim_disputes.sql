
  
  create view "healthcare"."dev_staging"."stg_claims__claim_disputes__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_disputes"
)

select * from source
  );
