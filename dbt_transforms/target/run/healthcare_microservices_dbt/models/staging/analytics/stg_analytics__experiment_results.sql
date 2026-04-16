
  
  create view "healthcare"."dev_staging"."stg_analytics__experiment_results__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."experiment_results"
)

select * from source
  );
