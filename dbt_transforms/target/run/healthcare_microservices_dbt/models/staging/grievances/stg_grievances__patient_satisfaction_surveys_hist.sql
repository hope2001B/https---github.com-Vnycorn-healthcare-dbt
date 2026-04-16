
  
  create view "healthcare"."dev_staging"."stg_grievances__patient_satisfaction_surveys_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."csat_surveys_hist"
)

select * from source
  );
