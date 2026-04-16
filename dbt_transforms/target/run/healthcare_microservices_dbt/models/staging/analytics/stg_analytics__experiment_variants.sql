
  
  create view "healthcare"."dev_staging"."stg_analytics__experiment_variants__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."experiment_variants"
)

select * from source
  );
