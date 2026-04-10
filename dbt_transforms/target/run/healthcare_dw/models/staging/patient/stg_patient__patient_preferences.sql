
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_preferences__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_preferences"
)

select * from source
  );
