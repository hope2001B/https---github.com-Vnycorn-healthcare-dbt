
  
  create view "food_delivery"."dev_staging"."stg_provider__provider_patient_assignments__dbt_tmp" as (
    

select * from "food_delivery"."RAW_DRIVER"."driver_assignments"
  );
