
  
  create view "healthcare"."dev_staging"."stg_analytics__pipeline_runs__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."pipeline_runs"
  );
