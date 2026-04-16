
  
  create view "healthcare"."dev_staging"."stg_grievances__grievance_compensation_requests_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."compensation_requests_hist"
)

select * from source
  );
