
  
  create view "healthcare"."dev_staging"."stg_grievances__grievance_compensation_requests__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."compensation_requests"
)

select * from source
  );
