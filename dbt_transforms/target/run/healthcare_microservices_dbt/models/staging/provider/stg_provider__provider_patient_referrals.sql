
  
  create view "healthcare"."dev_staging"."stg_provider__provider_patient_referrals__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_referrals"
)

select * from source
  );
