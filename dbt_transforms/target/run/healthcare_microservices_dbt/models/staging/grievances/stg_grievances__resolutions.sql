
  
  create view "healthcare"."dev_staging"."stg_grievances__resolutions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."resolutions"
)

select * from source
  );
