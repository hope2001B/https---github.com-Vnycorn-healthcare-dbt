
  
  create view "healthcare"."dev_staging"."stg_patient__patient_insurance_subscription_history__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."subscription_history"
  );
