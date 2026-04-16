
  
  create view "healthcare"."dev_staging"."stg_patient__patient_notifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_notifications"
)

select * from source
  );
