
  
  create view "healthcare"."dev_staging"."stg_platform__patient_support_tickets__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."support_tickets"
)

select * from source
  );
