
  
  create view "food_delivery"."dev_staging"."stg_grievances__patient_satisfaction_surveys__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."csat_surveys"
)

select * from source
  );
