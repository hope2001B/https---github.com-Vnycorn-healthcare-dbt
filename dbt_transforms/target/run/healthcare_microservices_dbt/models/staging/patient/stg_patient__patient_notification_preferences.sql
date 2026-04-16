
  
  create view "healthcare"."dev_staging"."stg_patient__patient_notification_preferences__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_notification_preferences"
  );
