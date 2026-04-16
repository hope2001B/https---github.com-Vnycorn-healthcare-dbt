
  
  create view "healthcare"."dev_staging"."stg_claims__billing_accounts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."billing_accounts"
)

select * from source
  );
