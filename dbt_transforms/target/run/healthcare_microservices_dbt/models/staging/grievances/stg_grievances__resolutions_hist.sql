
  
  create view "healthcare"."dev_staging"."stg_grievances__resolutions_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."resolutions_hist"
)

select * from source
  );
