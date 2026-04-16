
  
  create view "healthcare"."dev_staging"."stg_patient__patient_insurance_subscriptions_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_subscriptions_hist"
  );
