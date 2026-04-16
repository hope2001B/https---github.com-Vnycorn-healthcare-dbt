
  
  create view "healthcare"."dev_staging"."stg_grievances__approval_workflows__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."approval_workflows"
)

select * from source
  );
