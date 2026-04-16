
  
  create view "healthcare"."dev_staging"."stg_analytics__session_data__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."session_data"
)

select * from source
  );
