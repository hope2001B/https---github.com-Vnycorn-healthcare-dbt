
  
  create view "healthcare"."dev_staging"."stg_patient__patient_communication_preferences__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_email_preferences"
  );
