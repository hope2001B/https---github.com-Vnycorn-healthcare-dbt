
  
  create view "healthcare"."dev_staging"."stg_platform__patient_special_instructions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."special_instructions"
)

select * from source
  );
