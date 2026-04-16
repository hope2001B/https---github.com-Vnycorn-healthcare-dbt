
  
  create view "healthcare"."dev_staging"."stg_claims__refund_reasons__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refund_reasons"
)

select * from source
  );
