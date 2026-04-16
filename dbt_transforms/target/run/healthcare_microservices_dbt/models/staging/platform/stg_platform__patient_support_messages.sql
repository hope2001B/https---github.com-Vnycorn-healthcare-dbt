
  
  create view "healthcare"."dev_staging"."stg_platform__patient_support_messages__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."support_messages"
)

select * from source
  );
