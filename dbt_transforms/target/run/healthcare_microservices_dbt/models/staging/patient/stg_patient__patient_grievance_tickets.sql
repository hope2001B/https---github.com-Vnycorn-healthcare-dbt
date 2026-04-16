
  
  create view "healthcare"."dev_staging"."stg_patient__patient_grievance_tickets__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_support_tickets"
)

select * from source
  );
