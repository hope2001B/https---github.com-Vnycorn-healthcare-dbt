
  
  create view "healthcare"."dev_staging"."stg_analytics__experiments_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."experiments_hist"
)

select * from source
  );
