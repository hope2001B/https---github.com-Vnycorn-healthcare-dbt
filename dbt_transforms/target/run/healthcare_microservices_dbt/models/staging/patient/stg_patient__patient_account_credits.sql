
  
  create view "healthcare"."dev_staging"."stg_patient__patient_account_credits__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_credits"
)

select * from source
  );
