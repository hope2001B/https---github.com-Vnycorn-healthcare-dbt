
  
  create view "healthcare"."dev_staging"."stg_grievances__escalations__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."escalations"
)

select * from source
  );
