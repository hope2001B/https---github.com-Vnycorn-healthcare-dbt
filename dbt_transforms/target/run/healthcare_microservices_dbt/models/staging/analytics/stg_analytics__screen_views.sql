
  
  create view "healthcare"."dev_staging"."stg_analytics__screen_views__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."screen_views"
  );
