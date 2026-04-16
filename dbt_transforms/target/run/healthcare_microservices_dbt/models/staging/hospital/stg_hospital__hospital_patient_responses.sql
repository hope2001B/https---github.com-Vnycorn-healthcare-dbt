
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_patient_responses__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_responses"
)

select * from source
  );
