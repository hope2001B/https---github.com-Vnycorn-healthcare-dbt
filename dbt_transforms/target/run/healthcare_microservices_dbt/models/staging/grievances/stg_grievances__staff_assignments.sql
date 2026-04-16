
  
  create view "healthcare"."dev_staging"."stg_grievances__staff_assignments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."agent_assignments"
)

select * from source
  );
