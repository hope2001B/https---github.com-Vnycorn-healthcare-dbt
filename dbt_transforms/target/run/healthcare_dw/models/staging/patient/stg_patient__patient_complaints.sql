
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_complaints__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_complaints"
)

select * from source
  );
