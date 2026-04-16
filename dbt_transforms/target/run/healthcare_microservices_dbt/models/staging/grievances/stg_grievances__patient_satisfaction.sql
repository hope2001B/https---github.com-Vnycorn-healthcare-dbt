
  
  create view "healthcare"."dev_staging"."stg_grievances__patient_satisfaction__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."customer_satisfaction"
)

select * from source
  );
