
  
  create view "healthcare"."dev_staging"."stg_patient__patient_medical_search_history__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_search_history"
)

select * from source
  );
