
  
  create view "healthcare"."dev_staging"."stg_grievances__staff_assignments_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."agent_assignments_hist"
)

select * from source
  );
