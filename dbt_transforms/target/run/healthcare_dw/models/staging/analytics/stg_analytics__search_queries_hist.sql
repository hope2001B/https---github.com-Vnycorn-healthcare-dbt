
  
  create view "food_delivery"."dev_staging"."stg_analytics__search_queries_hist__dbt_tmp" as (
    

select * from "food_delivery"."RAW_ANALYTICS"."search_queries_hist"
  );
