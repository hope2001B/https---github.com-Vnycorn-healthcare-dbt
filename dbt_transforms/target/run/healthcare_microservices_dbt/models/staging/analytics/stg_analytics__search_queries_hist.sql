
  
  create view "healthcare"."dev_staging"."stg_analytics__search_queries_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."search_queries_hist"
  );
