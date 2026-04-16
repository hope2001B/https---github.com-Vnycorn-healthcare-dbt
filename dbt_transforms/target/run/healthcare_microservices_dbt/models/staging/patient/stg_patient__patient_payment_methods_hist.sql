
  
  create view "healthcare"."dev_staging"."stg_patient__patient_payment_methods_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_payment_methods_hist"
  );
