
  
  create view "healthcare"."dev_staging"."stg_grievances__escalation_reasons__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."escalation_reasons"
)

select * from source
  );
