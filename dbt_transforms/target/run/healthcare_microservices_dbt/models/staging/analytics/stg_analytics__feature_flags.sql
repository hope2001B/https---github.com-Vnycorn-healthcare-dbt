
  
  create view "healthcare"."dev_staging"."stg_analytics__feature_flags__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."feature_flags"
)

select * from source
  );
