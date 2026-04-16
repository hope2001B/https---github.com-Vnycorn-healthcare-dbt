
  
  create view "healthcare"."dev_staging"."stg_platform__claim_refund_reasons__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."refund_reasons"
)

select * from source
  );
