
  
  create view "healthcare"."dev_staging"."stg_grievances__staff_performance_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."agent_performance_hist"
)

select * from source
  );
