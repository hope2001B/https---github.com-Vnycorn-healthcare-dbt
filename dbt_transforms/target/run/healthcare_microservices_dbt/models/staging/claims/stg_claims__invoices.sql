
  
  create view "healthcare"."dev_staging"."stg_claims__invoices__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."invoices"
)

select * from source
  );
