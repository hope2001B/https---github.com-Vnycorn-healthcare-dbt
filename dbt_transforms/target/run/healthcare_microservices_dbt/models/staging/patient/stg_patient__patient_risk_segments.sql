
  
  create view "healthcare"."dev_staging"."stg_patient__patient_risk_segments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_segments"
)

select * from source
  );
