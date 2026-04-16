
  
  create view "healthcare"."dev_staging"."stg_patient__patient_preferences__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_preferences"
)

select * from source
  );
