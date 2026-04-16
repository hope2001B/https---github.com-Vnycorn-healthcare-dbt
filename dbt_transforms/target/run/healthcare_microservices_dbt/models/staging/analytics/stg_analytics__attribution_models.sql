
  
  create view "healthcare"."dev_staging"."stg_analytics__attribution_models__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."attribution_models"
  );
