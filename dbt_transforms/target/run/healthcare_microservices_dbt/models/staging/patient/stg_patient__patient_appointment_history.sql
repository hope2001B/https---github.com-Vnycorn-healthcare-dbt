
  
  create view "healthcare"."dev_staging"."stg_patient__patient_appointment_history__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_cart_history"
)

select * from source
  );
