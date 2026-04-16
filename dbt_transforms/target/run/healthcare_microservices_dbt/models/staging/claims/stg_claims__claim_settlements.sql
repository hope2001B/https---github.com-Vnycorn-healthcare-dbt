
  
  create view "healthcare"."dev_staging"."stg_claims__claim_settlements__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_settlements"
)

select * from source
  );
