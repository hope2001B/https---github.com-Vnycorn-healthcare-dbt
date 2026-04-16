
  
  create view "healthcare"."dev_staging"."stg_patient__patient_health_outcomes__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_lifetime_value"
)

select * from source
  );
