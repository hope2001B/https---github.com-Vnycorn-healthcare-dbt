
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_payment_methods_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_payment_methods_hist"
  );
