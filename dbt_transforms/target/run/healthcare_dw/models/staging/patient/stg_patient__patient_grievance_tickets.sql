
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_grievance_tickets__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_support_tickets"
)

select * from source
  );
