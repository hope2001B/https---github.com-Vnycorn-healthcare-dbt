
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_account_credits__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_credits"
)

select * from source
  );
