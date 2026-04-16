
  
  create view "healthcare"."dev_staging"."stg_analytics__search_results__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."search_results"
)

select * from source
  );
