
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_appointment_history__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_cart_history"
)

select * from source
  );
