
  
  create view "healthcare"."dev_staging"."stg_claims__patient_account_balances__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."gift_card_balances"
)

select * from source
  );
