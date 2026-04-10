
  
  create view "food_delivery"."dev_staging"."stg_analytics__pipeline_runs__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."pipeline_runs"
  );
