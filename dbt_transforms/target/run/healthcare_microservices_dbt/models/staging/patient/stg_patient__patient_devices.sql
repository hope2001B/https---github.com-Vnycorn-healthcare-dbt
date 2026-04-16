
  
  create view "healthcare"."dev_staging"."stg_patient__patient_devices__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_devices"
)

select * from source
  );
