
  
  create view "healthcare"."dev_staging"."stg_patient__patient_addresses_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_addresses_hist"
)

select * from source
  );
