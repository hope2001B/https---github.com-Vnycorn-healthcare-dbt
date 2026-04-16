
  
  create view "healthcare"."dev_staging"."stg_claims__patient_wallet_balances__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."wallet_balances"
)

select * from source
  );
