
  
  create view "healthcare"."dev_staging"."stg_analytics__search_queries__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."search_queries"
)

select * from source
  );
