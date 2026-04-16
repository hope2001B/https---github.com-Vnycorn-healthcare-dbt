
  
  create view "healthcare"."dev_staging"."stg_grievances__grievance_compensation_types__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."compensation_types"
)

select * from source
  );
