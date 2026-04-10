
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_saved_appointments__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_saved_orders"
  );
