
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_insurance_subscriptions_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_subscriptions_hist"
  );
