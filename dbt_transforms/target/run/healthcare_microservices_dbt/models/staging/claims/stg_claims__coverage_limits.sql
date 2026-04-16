
  
  create view "healthcare"."dev_staging"."stg_claims__coverage_limits__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_limits"
)

select * from source
  );
