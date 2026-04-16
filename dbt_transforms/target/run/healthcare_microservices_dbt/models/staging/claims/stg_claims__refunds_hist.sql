
  
  create view "healthcare"."dev_staging"."stg_claims__refunds_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refunds_hist"
)

select * from source
  );
