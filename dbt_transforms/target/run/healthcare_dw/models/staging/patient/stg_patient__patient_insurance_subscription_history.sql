
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_insurance_subscription_history__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."subscription_history"
  );
