
  
  create view "food_delivery"."dev_staging"."stg_claims__patient_account_transactions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."gift_card_transactions"
)

select * from source
  );
