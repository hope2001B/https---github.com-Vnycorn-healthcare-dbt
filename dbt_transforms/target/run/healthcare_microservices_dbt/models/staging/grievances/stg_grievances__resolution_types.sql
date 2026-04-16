
  
  create view "healthcare"."dev_staging"."stg_grievances__resolution_types__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."resolution_types"
)

select * from source
  );
