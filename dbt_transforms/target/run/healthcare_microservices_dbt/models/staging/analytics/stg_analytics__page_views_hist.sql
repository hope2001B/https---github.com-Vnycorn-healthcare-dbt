
  
  create view "healthcare"."dev_staging"."stg_analytics__page_views_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."page_views_hist"
  );
