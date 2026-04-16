
  
  create view "healthcare"."dev_staging"."stg_analytics__search_rankings_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."search_rankings_hist"
  );
