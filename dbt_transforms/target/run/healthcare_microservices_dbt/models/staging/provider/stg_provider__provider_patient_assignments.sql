
  
  create view "healthcare"."dev_staging"."stg_provider__provider_patient_assignments__dbt_tmp" as (
    

select * from "healthcare"."RAW_DRIVER"."driver_assignments"
  );
