
  
  create view "healthcare"."dev_staging"."stg_patient__patient_care_program_tiers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_loyalty"
)

select * from source
  );
